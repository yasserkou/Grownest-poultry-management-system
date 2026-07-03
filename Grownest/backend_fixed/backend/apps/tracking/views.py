from django.utils import timezone
from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.permissions import IsAuthenticated

from apps.accounts.permissions import IsAdminOrEleveur, IsAdmin
from apps.accounts.utils import success_response, created_response, error_response, not_found_response

from .models import BreedType, VaccinationTemplate, Hangar, Lot, VaccinRecord, FeedStock
from .serializers import (
    BreedTypeSerializer,
    VaccinationTemplateSerializer,
    HangarSerializer,
    LotSerializer,
    LotWithFeedsSerializer,
    MortalityInputSerializer,
    VaccinRecordSerializer,
    VaccinMarkDoneSerializer,
    FeedStockSerializer,
    FeedConsumeSerializer,
)
from .services import (
    generate_vaccin_records_for_lot,
    apply_mortality,
    consume_feed,
)


# ─────────────────────────────────────────────
# BreedType  (read-only for eleveurs, full CRUD for admins)
# ─────────────────────────────────────────────

class BreedTypeViewSet(viewsets.ModelViewSet):
    serializer_class = BreedTypeSerializer

    def get_queryset(self):
        return BreedType.objects.filter(is_active=True)

    def get_permissions(self):
        if self.action in ('list', 'retrieve'):
            return [IsAuthenticated()]
        return [IsAdmin()]

    def list(self, request, *args, **kwargs):
        qs = self.get_queryset()
        return success_response(BreedTypeSerializer(qs, many=True).data)

    def retrieve(self, request, *args, **kwargs):
        obj = self.get_object()
        return success_response(BreedTypeSerializer(obj).data)

    def create(self, request, *args, **kwargs):
        serializer = BreedTypeSerializer(data=request.data)
        if serializer.is_valid():
            serializer.save()
            return created_response(serializer.data)
        return error_response(serializer.errors)

    def update(self, request, *args, **kwargs):
        partial = kwargs.pop('partial', False)
        obj = self.get_object()
        serializer = BreedTypeSerializer(obj, data=request.data, partial=partial)
        if serializer.is_valid():
            serializer.save()
            return success_response(serializer.data)
        return error_response(serializer.errors)

    def destroy(self, request, *args, **kwargs):
        obj = self.get_object()
        obj.is_active = False
        obj.save()
        return success_response({"message": "Breed type deactivated."})


# ─────────────────────────────────────────────
# VaccinationTemplate  (admin only)
# ─────────────────────────────────────────────

class VaccinationTemplateViewSet(viewsets.ModelViewSet):
    serializer_class   = VaccinationTemplateSerializer
    permission_classes = [IsAdmin]
    queryset           = VaccinationTemplate.objects.all().order_by('scheduled_day')

    def list(self, request, *args, **kwargs):
        return success_response(VaccinationTemplateSerializer(self.queryset, many=True).data)

    def retrieve(self, request, *args, **kwargs):
        return success_response(VaccinationTemplateSerializer(self.get_object()).data)

    def create(self, request, *args, **kwargs):
        s = VaccinationTemplateSerializer(data=request.data)
        if s.is_valid():
            s.save()
            return created_response(s.data)
        return error_response(s.errors)

    def update(self, request, *args, **kwargs):
        partial = kwargs.pop('partial', False)
        s = VaccinationTemplateSerializer(self.get_object(), data=request.data, partial=partial)
        if s.is_valid():
            s.save()
            return success_response(s.data)
        return error_response(s.errors)

    def destroy(self, request, *args, **kwargs):
        self.get_object().delete()
        return success_response({"message": "Template deleted."})


# ─────────────────────────────────────────────
# Hangar
# ─────────────────────────────────────────────

class HangarViewSet(viewsets.ModelViewSet):
    serializer_class   = HangarSerializer
    permission_classes = [IsAdminOrEleveur]

    def get_queryset(self):
        return Hangar.objects.filter(user=self.request.user).order_by('nom')

    def list(self, request, *args, **kwargs):
        return success_response(HangarSerializer(self.get_queryset(), many=True).data)

    def retrieve(self, request, *args, **kwargs):
        return success_response(HangarSerializer(self.get_object()).data)

    def create(self, request, *args, **kwargs):
        s = HangarSerializer(data=request.data)
        if s.is_valid():
            s.save(user=request.user)
            return created_response(s.data)
        return error_response(s.errors)

    def update(self, request, *args, **kwargs):
        partial = kwargs.pop('partial', False)
        s = HangarSerializer(self.get_object(), data=request.data, partial=partial)
        if s.is_valid():
            s.save()
            return success_response(s.data)
        return error_response(s.errors)

    def destroy(self, request, *args, **kwargs):
        self.get_object().delete()
        return success_response({"message": "Hangar deleted."})

    @action(detail=True, methods=['post'], url_path='mark-full')
    def mark_full(self, request, pk=None):
        hangar = self.get_object()
        hangar.is_full = True
        hangar.save()
        return success_response(HangarSerializer(hangar).data)

    @action(detail=True, methods=['post'], url_path='clear')
    def clear(self, request, pk=None):
        hangar = self.get_object()
        hangar.is_full = False
        hangar.save()
        return success_response(HangarSerializer(hangar).data)

    @action(detail=True, methods=['get'], url_path='capacite')
    def capacite(self, request, pk=None):
        """GET /api/tracking/hangars/{id}/capacite/ — capacity info."""
        hangar = self.get_object()
        return success_response({
            'capacite':          hangar.capacite,
            'occupes':           hangar.occupes,
            'places_libres':     hangar.places_libres,
            'est_plein_capacite': hangar.est_plein_capacite,
        })


# ─────────────────────────────────────────────
# Lot
# ─────────────────────────────────────────────

class LotViewSet(viewsets.ModelViewSet):
    permission_classes = [IsAdminOrEleveur]

    def get_serializer_class(self):
        # Always include nested feed_stocks + vaccins so the Flutter app
        # can render a lot's full state (vaccination schedule, feed stock)
        # from a single GET /api/tracking/lots/ call.
        return LotWithFeedsSerializer

    def get_queryset(self):
        return (
            Lot.objects.filter(user=self.request.user)
            .select_related('hangar', 'breed')
            .prefetch_related('feed_stocks', 'vaccins')
        )

    def list(self, request, *args, **kwargs):
        return success_response(LotWithFeedsSerializer(self.get_queryset(), many=True).data)

    def retrieve(self, request, *args, **kwargs):
        return success_response(LotWithFeedsSerializer(self.get_object()).data)

    def create(self, request, *args, **kwargs):
        s = LotSerializer(data=request.data)
        if not s.is_valid():
            return error_response(s.errors)

        lot = s.save(user=request.user)

        # Auto-generate vaccination schedule
        generate_vaccin_records_for_lot(lot)

        # Record purchase expense in Finance
        _record_lot_purchase_expense(lot)

        return created_response(LotWithFeedsSerializer(lot).data)

    def update(self, request, *args, **kwargs):
        partial = kwargs.pop('partial', False)
        s = LotSerializer(self.get_object(), data=request.data, partial=partial)
        if s.is_valid():
            s.save()
            return success_response(LotWithFeedsSerializer(s.instance).data)
        return error_response(s.errors)

    def destroy(self, request, *args, **kwargs):
        lot = self.get_object()
        lot.delete()
        return success_response({"message": "Lot deleted."})

    # ── Custom actions ─────────────────────────────────────────

    @action(detail=True, methods=['post'], url_path='mortality')
    def mortality(self, request, pk=None):
        """
        POST /api/tracking/lots/{id}/mortality/
        Body: { "morts_today": 5, "reason": "optional" }
        """
        lot = self.get_object()
        s   = MortalityInputSerializer(data=request.data)
        if not s.is_valid():
            return error_response(s.errors)

        result = apply_mortality(lot, s.validated_data['morts_today'])

        # Create an alert for this mortality event
        reason = s.validated_data.get('reason') or f"{result['morts_applied']} deaths recorded"
        _create_mortality_alert(lot, result['morts_applied'], reason)

        # Record mortality loss in Finance ledger
        _record_mortality_loss(lot, result['morts_applied'])

        return success_response({
            "lot_id":          lot.id,
            "morts_applied":   result['morts_applied'],
            "total_morts":     lot.morts,
            "restants":        result['restants'],
            "mort_percentage": result['mort_percentage'],
            "lot":             LotWithFeedsSerializer(lot).data,
        })

    @action(detail=True, methods=['post'], url_path='generate-vaccins')
    def generate_vaccins(self, request, pk=None):
        """
        POST /api/tracking/lots/{id}/generate-vaccins/
        Regenerates vaccination schedule from active templates (idempotent).
        """
        lot     = self.get_object()
        created = generate_vaccin_records_for_lot(lot)
        return success_response({
            "created": VaccinRecordSerializer(created, many=True).data,
            "message": f"{len(created)} vaccine record(s) generated.",
        })


# ─────────────────────────────────────────────
# VaccinRecord
# ─────────────────────────────────────────────

class VaccinRecordViewSet(viewsets.ModelViewSet):
    permission_classes = [IsAdminOrEleveur]
    serializer_class   = VaccinRecordSerializer

    def get_queryset(self):
        qs = VaccinRecord.objects.filter(
            lot__user=self.request.user,
            is_deleted=False,
        ).select_related('lot')

        lot_id = self.request.query_params.get('lot_id')
        if lot_id:
            qs = qs.filter(lot_id=lot_id)
        return qs

    def list(self, request, *args, **kwargs):
        return success_response(VaccinRecordSerializer(self.get_queryset(), many=True).data)

    def retrieve(self, request, *args, **kwargs):
        return success_response(VaccinRecordSerializer(self.get_object()).data)

    # Creation is handled by lot create / generate-vaccins; block direct POST
    def create(self, request, *args, **kwargs):
        return error_response(
            message="Create vaccine records via POST /lots/{id}/generate-vaccins/",
            status=status.HTTP_405_METHOD_NOT_ALLOWED,
        )

    @action(detail=True, methods=['post'], url_path='mark-done')
    def mark_done(self, request, pk=None):
        record = self.get_object()
        s      = VaccinMarkDoneSerializer(data=request.data)
        if not s.is_valid():
            return error_response(s.errors)

        record.is_done  = True
        record.date_done = s.validated_data.get('date_done') or timezone.now().date()
        record.save(update_fields=['is_done', 'date_done'])
        return success_response(VaccinRecordSerializer(record).data)

    def destroy(self, request, *args, **kwargs):
        record            = self.get_object()
        record.is_deleted = True
        record.save(update_fields=['is_deleted'])
        return success_response({"message": "Vaccine record deleted."})


# ─────────────────────────────────────────────
# FeedStock  (Alimentation)
# ─────────────────────────────────────────────

class FeedStockViewSet(viewsets.ModelViewSet):
    permission_classes = [IsAdminOrEleveur]
    serializer_class   = FeedStockSerializer

    def get_queryset(self):
        qs = FeedStock.objects.filter(lot__user=self.request.user).select_related('lot')
        lot_id = self.request.query_params.get('lot_id')
        if lot_id:
            qs = qs.filter(lot_id=lot_id)
        return qs

    def list(self, request, *args, **kwargs):
        return success_response(FeedStockSerializer(self.get_queryset(), many=True).data)

    def retrieve(self, request, *args, **kwargs):
        return success_response(FeedStockSerializer(self.get_object()).data)

    def create(self, request, *args, **kwargs):
        # Validate that the lot belongs to this user
        lot_id = request.data.get('lot')
        if lot_id:
            try:
                Lot.objects.get(id=lot_id, user=request.user)
            except Lot.DoesNotExist:
                return error_response(
                    message="Lot not found or does not belong to you.",
                    status=status.HTTP_404_NOT_FOUND,
                )

        s = FeedStockSerializer(data=request.data)
        if s.is_valid():
            feed = s.save()
            # Record feed purchase as expense in Finance
            _record_feed_expense(feed)
            return created_response(FeedStockSerializer(feed).data)
        return error_response(s.errors)

    def update(self, request, *args, **kwargs):
        partial = kwargs.pop('partial', False)
        s = FeedStockSerializer(self.get_object(), data=request.data, partial=partial)
        if s.is_valid():
            s.save()
            return success_response(FeedStockSerializer(s.instance).data)
        return error_response(s.errors)

    def destroy(self, request, *args, **kwargs):
        self.get_object().delete()
        return success_response({"message": "Feed stock deleted."})

    @action(detail=True, methods=['post'], url_path='consume')
    def consume(self, request, pk=None):
        """
        POST /api/tracking/feed/{id}/consume/
        Body: { "amount": 25.5 }
        """
        feed = self.get_object()
        s    = FeedConsumeSerializer(data=request.data)
        if not s.is_valid():
            return error_response(s.errors)

        result = consume_feed(feed, s.validated_data['amount'])

        # Trigger alimentation alert if stock depleted
        if result['depleted']:
            _create_alimentation_alert(feed)

        return success_response(FeedStockSerializer(result['feed_stock']).data)


# ─────────────────────────────────────────────
# Internal helpers  (deferred imports to avoid circulars)
# ─────────────────────────────────────────────

def _create_mortality_alert(lot, count, reason):
    """Create an Alert record for a mortality event."""
    try:
        from apps.alert.models import Alert
        Alert.objects.create(
            user   = lot.user,
            type   = Alert.Type.MORTALITY,
            lot    = lot.nom,
            reason = reason,
            number = count,
        )
    except Exception:
        pass   # Never let alert creation break the main operation


def _create_alimentation_alert(feed_stock):
    """Create an Alert record when feed is depleted."""
    try:
        from apps.alert.models import Alert
        Alert.objects.create(
            user     = feed_stock.lot.user,
            type     = Alert.Type.ALIMENTATION,
            lot      = feed_stock.lot.nom,
            reason   = f"Feed stock depleted: {feed_stock.feed_type}",
            food     = feed_stock.feed_type,
            quantity = feed_stock.quantity,
        )
    except Exception:
        pass


def _record_lot_purchase_expense(lot):
    """Create a Depense entry for the chick purchase price."""
    try:
        from apps.finance.models import Depense, FinanceLedger
        if lot.prix_achat and float(lot.prix_achat) > 0:
            total = float(lot.prix_achat) * lot.nombre
            Depense.objects.create(
                user     = lot.user,
                type     = 'Achat poussins',
                name     = f"Achat poussins - {lot.nom}",
                lot      = lot.nom,
                price    = lot.prix_achat,
                quantity = lot.nombre,
            )
            ledger, _ = FinanceLedger.objects.get_or_create(user=lot.user)
            ledger.loss = float(ledger.loss) + total
            ledger.save(update_fields=['loss'])
    except Exception:
        pass


def _record_mortality_loss(lot, count):
    """Add mortality loss value to the Finance ledger."""
    try:
        from apps.finance.models import FinanceLedger
        if count > 0 and float(lot.prix_achat) > 0:
            loss = float(lot.prix_achat) * count
            ledger, _ = FinanceLedger.objects.get_or_create(user=lot.user)
            ledger.loss = float(ledger.loss) + loss
            ledger.save(update_fields=['loss'])
    except Exception:
        pass


def _record_feed_expense(feed_stock):
    """Create a Depense entry and update ledger when feed is purchased."""
    try:
        from apps.finance.models import Depense, FinanceLedger
        total = float(feed_stock.price) * float(feed_stock.quantity)
        if total > 0:
            Depense.objects.create(
                user     = feed_stock.lot.user,
                type     = 'Alimentation',
                name     = f"Aliment - {feed_stock.feed_type}",
                lot      = feed_stock.lot.nom,
                price    = feed_stock.price,
                quantity = float(feed_stock.quantity),
            )
            ledger, _ = FinanceLedger.objects.get_or_create(user=feed_stock.lot.user)
            ledger.loss = float(ledger.loss) + total
            ledger.save(update_fields=['loss'])
    except Exception:
        pass
