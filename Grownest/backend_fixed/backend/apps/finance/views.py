from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.views import APIView
from rest_framework.permissions import IsAuthenticated

from apps.accounts.permissions import IsAdminOrEleveur
from apps.accounts.utils import success_response, created_response, error_response, not_found_response

from .models import FinanceLedger, Vente, Depense, PrixDepense, Facture, Employee, SoldLot
from .serializers import (
    FinanceLedgerSerializer, LedgerAdjustSerializer,
    VenteSerializer, DepenseSerializer, PrixDepenseSerializer,
    FactureSerializer, FactureEntrySerializer,
    EmployeeSerializer, SalaryEntrySerializer,
    SoldLotSerializer,
)


# ─────────────────────────────────────────────
# Finance Ledger
# ─────────────────────────────────────────────

class FinanceLedgerView(APIView):
    permission_classes = [IsAdminOrEleveur]

    def _get_ledger(self, user):
        ledger, _ = FinanceLedger.objects.get_or_create(user=user)
        return ledger

    def get(self, request):
        return success_response(FinanceLedgerSerializer(self._get_ledger(request.user)).data)

    def post(self, request):
        """
        POST /api/finance/ledger/
        Body: { "action": "add_revenue"|"add_loss"|"deduct_revenue"|"deduct_loss"|"reset", "amount": X }
        """
        action_type = request.data.get('action')
        ledger = self._get_ledger(request.user)

        if action_type == 'reset':
            ledger.revenue = 0
            ledger.loss    = 0
            ledger.save()
            return success_response(FinanceLedgerSerializer(ledger).data)

        s = LedgerAdjustSerializer(data=request.data)
        if not s.is_valid():
            return error_response(s.errors)

        amount = float(s.validated_data['amount'])

        if action_type == 'add_revenue':
            ledger.revenue = float(ledger.revenue) + amount
        elif action_type == 'deduct_revenue':
            ledger.revenue = max(float(ledger.revenue) - amount, 0)
        elif action_type == 'add_loss':
            ledger.loss = float(ledger.loss) + amount
        elif action_type == 'deduct_loss':
            ledger.loss = max(float(ledger.loss) - amount, 0)
        else:
            return error_response(
                message="Invalid action. Use: add_revenue, deduct_revenue, add_loss, deduct_loss, reset"
            )

        ledger.save()
        return success_response(FinanceLedgerSerializer(ledger).data)


# ─────────────────────────────────────────────
# Vente ViewSet
# ─────────────────────────────────────────────

class VenteViewSet(viewsets.ModelViewSet):
    permission_classes = [IsAdminOrEleveur]
    serializer_class   = VenteSerializer

    def get_queryset(self):
        qs = Vente.objects.filter(user=self.request.user)
        lot_nom = self.request.query_params.get('lot_nom')
        if lot_nom:
            qs = qs.filter(lot_nom__icontains=lot_nom)
        return qs

    def list(self, request, *args, **kwargs):
        return success_response(VenteSerializer(self.get_queryset(), many=True).data)

    def retrieve(self, request, *args, **kwargs):
        return success_response(VenteSerializer(self.get_object()).data)

    def create(self, request, *args, **kwargs):
        s = VenteSerializer(data=request.data)
        if not s.is_valid():
            return error_response(s.errors)

        vente = s.save(user=request.user)

        # Update ledger: add revenue
        ledger, _ = FinanceLedger.objects.get_or_create(user=request.user)
        ledger.revenue = float(ledger.revenue) + float(vente.total)
        ledger.save(update_fields=['revenue'])

        return created_response(VenteSerializer(vente).data)

    def update(self, request, *args, **kwargs):
        partial = kwargs.pop('partial', False)
        old_vente = self.get_object()
        old_total = float(old_vente.total)

        s = VenteSerializer(old_vente, data=request.data, partial=partial)
        if not s.is_valid():
            return error_response(s.errors)

        vente = s.save()

        # Adjust ledger: remove old, add new total
        ledger, _ = FinanceLedger.objects.get_or_create(user=request.user)
        ledger.revenue = max(float(ledger.revenue) - old_total, 0) + float(vente.total)
        ledger.save(update_fields=['revenue'])

        return success_response(VenteSerializer(vente).data)

    def destroy(self, request, *args, **kwargs):
        vente = self.get_object()
        total = float(vente.total)

        # Deduct from ledger before deleting
        ledger, _ = FinanceLedger.objects.get_or_create(user=request.user)
        ledger.revenue = max(float(ledger.revenue) - total, 0)
        ledger.save(update_fields=['revenue'])

        vente.delete()
        return success_response({"message": "Vente deleted."})


# ─────────────────────────────────────────────
# Depense ViewSet
# ─────────────────────────────────────────────

class DepenseViewSet(viewsets.ModelViewSet):
    permission_classes = [IsAdminOrEleveur]
    serializer_class   = DepenseSerializer

    def get_queryset(self):
        qs = Depense.objects.filter(user=self.request.user)
        dep_type = self.request.query_params.get('type')
        if dep_type:
            qs = qs.filter(type__icontains=dep_type)
        lot = self.request.query_params.get('lot')
        if lot:
            qs = qs.filter(lot__icontains=lot)
        return qs

    def list(self, request, *args, **kwargs):
        return success_response(DepenseSerializer(self.get_queryset(), many=True).data)

    def retrieve(self, request, *args, **kwargs):
        return success_response(DepenseSerializer(self.get_object()).data)

    def create(self, request, *args, **kwargs):
        s = DepenseSerializer(data=request.data)
        if s.is_valid():
            depense = s.save(user=request.user)
            # Update ledger: add loss
            ledger, _ = FinanceLedger.objects.get_or_create(user=request.user)
            ledger.loss = float(ledger.loss) + depense.total
            ledger.save(update_fields=['loss'])
            return created_response(DepenseSerializer(depense).data)
        return error_response(s.errors)

    def update(self, request, *args, **kwargs):
        partial = kwargs.pop('partial', False)
        old     = self.get_object()
        old_total = old.total
        s = DepenseSerializer(old, data=request.data, partial=partial)
        if s.is_valid():
            dep = s.save()
            ledger, _ = FinanceLedger.objects.get_or_create(user=request.user)
            ledger.loss = max(float(ledger.loss) - old_total, 0) + dep.total
            ledger.save(update_fields=['loss'])
            return success_response(DepenseSerializer(dep).data)
        return error_response(s.errors)

    def destroy(self, request, *args, **kwargs):
        dep = self.get_object()
        total = dep.total
        ledger, _ = FinanceLedger.objects.get_or_create(user=request.user)
        ledger.loss = max(float(ledger.loss) - total, 0)
        ledger.save(update_fields=['loss'])
        dep.delete()
        return success_response({"message": "Depense deleted."})


# ─────────────────────────────────────────────
# PrixDepense ViewSet
# ─────────────────────────────────────────────

class PrixDepenseViewSet(viewsets.ModelViewSet):
    permission_classes = [IsAdminOrEleveur]
    serializer_class   = PrixDepenseSerializer

    def get_queryset(self):
        return PrixDepense.objects.filter(user=self.request.user)

    def list(self, request, *args, **kwargs):
        return success_response(PrixDepenseSerializer(self.get_queryset(), many=True).data)

    def retrieve(self, request, *args, **kwargs):
        return success_response(PrixDepenseSerializer(self.get_object()).data)

    def create(self, request, *args, **kwargs):
        s = PrixDepenseSerializer(data=request.data)
        if s.is_valid():
            s.save(user=request.user)
            return created_response(s.data)
        return error_response(s.errors)

    def update(self, request, *args, **kwargs):
        partial = kwargs.pop('partial', False)
        s = PrixDepenseSerializer(self.get_object(), data=request.data, partial=partial)
        if s.is_valid():
            s.save()
            return success_response(s.data)
        return error_response(s.errors)

    def destroy(self, request, *args, **kwargs):
        self.get_object().delete()
        return success_response({"message": "Prix depense deleted."})


# ─────────────────────────────────────────────
# Facture ViewSet
# ─────────────────────────────────────────────

class FactureViewSet(viewsets.ViewSet):
    permission_classes = [IsAdminOrEleveur]

    VALID_TYPES = [t.value for t in Facture.Type]

    def _get_or_create(self, user, facture_type):
        obj, _ = Facture.objects.get_or_create(user=user, type=facture_type)
        return obj

    def list(self, request):
        """GET /api/finance/factures/ — return all three facture types for current user."""
        factures = [self._get_or_create(request.user, t) for t in self.VALID_TYPES]
        return success_response(FactureSerializer(factures, many=True).data)

    def retrieve(self, request, pk=None):
        """GET /api/finance/factures/{type}/ — get one facture by type."""
        if pk not in self.VALID_TYPES:
            return error_response(message=f"Invalid type. Must be one of: {self.VALID_TYPES}")
        facture = self._get_or_create(request.user, pk)
        return success_response(FactureSerializer(facture).data)

    @action(detail=True, methods=['post'], url_path='add-entry')
    def add_entry(self, request, pk=None):
        """POST /api/finance/factures/{type}/add-entry/"""
        if pk not in self.VALID_TYPES:
            return error_response(message=f"Invalid type.")
        s = FactureEntrySerializer(data=request.data)
        if not s.is_valid():
            return error_response(s.errors)

        facture = self._get_or_create(request.user, pk)
        entry   = facture.add_entry(
            amount=s.validated_data['amount'],
            date=s.validated_data.get('date'),
        )
        # Update ledger loss
        ledger, _ = FinanceLedger.objects.get_or_create(user=request.user)
        ledger.loss = float(ledger.loss) + float(entry['amount'])
        ledger.save(update_fields=['loss'])

        return success_response(FactureSerializer(facture).data)

    @action(detail=True, methods=['delete'], url_path='undo')
    def undo(self, request, pk=None):
        """DELETE /api/finance/factures/{type}/undo/ — remove last entry."""
        if pk not in self.VALID_TYPES:
            return error_response(message="Invalid type.")
        facture = self._get_or_create(request.user, pk)
        last = facture.undo_last_entry()
        if last is None:
            return error_response(message="No entries to undo.")

        # Deduct from ledger
        ledger, _ = FinanceLedger.objects.get_or_create(user=request.user)
        ledger.loss = max(float(ledger.loss) - float(last['amount']), 0)
        ledger.save(update_fields=['loss'])

        return success_response(FactureSerializer(facture).data)

    @action(detail=True, methods=['post'], url_path='reset')
    def reset_facture(self, request, pk=None):
        """POST /api/finance/factures/{type}/reset/"""
        if pk not in self.VALID_TYPES:
            return error_response(message="Invalid type.")
        facture = self._get_or_create(request.user, pk)
        facture.reset()
        return success_response(FactureSerializer(facture).data)


# ─────────────────────────────────────────────
# Employee ViewSet
# ─────────────────────────────────────────────

class EmployeeViewSet(viewsets.ModelViewSet):
    permission_classes = [IsAdminOrEleveur]
    serializer_class   = EmployeeSerializer

    def get_queryset(self):
        return Employee.objects.filter(user=self.request.user)

    def list(self, request, *args, **kwargs):
        return success_response(EmployeeSerializer(self.get_queryset(), many=True).data)

    def retrieve(self, request, *args, **kwargs):
        return success_response(EmployeeSerializer(self.get_object()).data)

    def create(self, request, *args, **kwargs):
        s = EmployeeSerializer(data=request.data)
        if s.is_valid():
            s.save(user=request.user)
            return created_response(s.data)
        return error_response(s.errors)

    def update(self, request, *args, **kwargs):
        partial = kwargs.pop('partial', False)
        s = EmployeeSerializer(self.get_object(), data=request.data, partial=partial)
        if s.is_valid():
            s.save()
            return success_response(s.data)
        return error_response(s.errors)

    def destroy(self, request, *args, **kwargs):
        self.get_object().delete()
        return success_response({"message": "Employee deleted."})

    @action(detail=True, methods=['post'], url_path='add-salary')
    def add_salary(self, request, pk=None):
        """POST /api/finance/employees/{id}/add-salary/"""
        employee = self.get_object()
        s = SalaryEntrySerializer(data=request.data)
        if not s.is_valid():
            return error_response(s.errors)

        entry = employee.add_salary(
            amount=s.validated_data['amount'],
            date=s.validated_data.get('date'),
        )
        # Update ledger loss
        ledger, _ = FinanceLedger.objects.get_or_create(user=request.user)
        ledger.loss = float(ledger.loss) + float(entry['amount'])
        ledger.save(update_fields=['loss'])

        return success_response(EmployeeSerializer(employee).data)

    @action(detail=True, methods=['delete'], url_path='undo-salary')
    def undo_salary(self, request, pk=None):
        """DELETE /api/finance/employees/{id}/undo-salary/"""
        employee = self.get_object()
        last = employee.undo_last_salary()
        if last is None:
            return error_response(message="No salary entries to undo.")

        ledger, _ = FinanceLedger.objects.get_or_create(user=request.user)
        ledger.loss = max(float(ledger.loss) - float(last['amount']), 0)
        ledger.save(update_fields=['loss'])

        return success_response(EmployeeSerializer(employee).data)

    @action(detail=False, methods=['delete'], url_path='reset')
    def reset(self, request):
        """DELETE /api/finance/employees/reset/ — removes all employees."""
        count, _ = Employee.objects.filter(user=request.user).delete()
        return success_response({"message": f"{count} employee(s) deleted."})


# ─────────────────────────────────────────────
# SoldLot ViewSet
# ─────────────────────────────────────────────

class SoldLotViewSet(viewsets.ModelViewSet):
    permission_classes = [IsAdminOrEleveur]
    serializer_class   = SoldLotSerializer

    def get_queryset(self):
        return SoldLot.objects.filter(user=self.request.user)

    def list(self, request, *args, **kwargs):
        return success_response(SoldLotSerializer(self.get_queryset(), many=True).data)

    def retrieve(self, request, *args, **kwargs):
        return success_response(SoldLotSerializer(self.get_object()).data)

    def create(self, request, *args, **kwargs):
        s = SoldLotSerializer(data=request.data)
        if s.is_valid():
            s.save(user=request.user)
            return created_response(s.data)
        return error_response(s.errors)

    def destroy(self, request, *args, **kwargs):
        self.get_object().delete()
        return success_response({"message": "Sold lot record deleted."})
