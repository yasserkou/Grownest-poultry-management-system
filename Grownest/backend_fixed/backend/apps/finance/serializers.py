from rest_framework import serializers
from .models import FinanceLedger, Vente, Depense, PrixDepense, Facture, Employee, SoldLot


class FinanceLedgerSerializer(serializers.ModelSerializer):
    profit = serializers.ReadOnlyField()

    class Meta:
        model  = FinanceLedger
        fields = ('revenue', 'loss', 'profit')


class LedgerAdjustSerializer(serializers.Serializer):
    amount = serializers.DecimalField(max_digits=14, decimal_places=2, min_value=0)


class VenteSerializer(serializers.ModelSerializer):
    class Meta:
        model  = Vente
        fields = ('id', 'lot_nom', 'quantity', 'price', 'total', 'date')
        read_only_fields = ('id',)

    def validate(self, attrs):
        if not attrs.get('total'):
            attrs['total'] = float(attrs['price']) * attrs['quantity']
        return attrs


class DepenseSerializer(serializers.ModelSerializer):
    total = serializers.ReadOnlyField()

    class Meta:
        model  = Depense
        fields = ('id', 'type', 'name', 'lot', 'price', 'quantity', 'total', 'date')
        read_only_fields = ('id', 'total')


class PrixDepenseSerializer(serializers.ModelSerializer):
    class Meta:
        model  = PrixDepense
        fields = ('id', 'name', 'type', 'price', 'date')
        read_only_fields = ('id',)


class FactureSerializer(serializers.ModelSerializer):
    class Meta:
        model  = Facture
        fields = ('id', 'type', 'history', 'history_stack')
        read_only_fields = ('id', 'history', 'history_stack')


class FactureEntrySerializer(serializers.Serializer):
    amount = serializers.DecimalField(max_digits=12, decimal_places=2, min_value=0)
    date   = serializers.CharField(required=False, allow_blank=True)


class EmployeeSerializer(serializers.ModelSerializer):
    total_paid = serializers.ReadOnlyField()

    class Meta:
        model  = Employee
        fields = ('id', 'nom', 'prenom', 'metier', 'history', 'history_stack', 'total_paid', 'created_at')
        read_only_fields = ('id', 'history', 'history_stack', 'total_paid', 'created_at')


class SalaryEntrySerializer(serializers.Serializer):
    amount = serializers.DecimalField(max_digits=12, decimal_places=2, min_value=0)
    date   = serializers.CharField(required=False, allow_blank=True)


class SoldLotSerializer(serializers.ModelSerializer):
    class Meta:
        model  = SoldLot
        fields = ('id', 'nom', 'sold_amount', 'bonus_amount', 'date')
        read_only_fields = ('id',)
