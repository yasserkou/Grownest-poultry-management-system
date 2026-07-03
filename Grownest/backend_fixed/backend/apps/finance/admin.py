from django.contrib import admin
from .models import FinanceLedger, Vente, Depense, PrixDepense, Facture, Employee, SoldLot


@admin.register(FinanceLedger)
class FinanceLedgerAdmin(admin.ModelAdmin):
    list_display  = ('user', 'revenue', 'loss', 'profit')
    search_fields = ('user__email',)

    def profit(self, obj):
        return obj.profit
    profit.short_description = 'Profit (DA)'


@admin.register(Vente)
class VenteAdmin(admin.ModelAdmin):
    list_display  = ('lot_nom', 'user', 'quantity', 'price', 'total', 'date')
    list_filter   = ('date',)
    search_fields = ('lot_nom', 'user__email')


@admin.register(Depense)
class DepenseAdmin(admin.ModelAdmin):
    list_display  = ('name', 'type', 'lot', 'user', 'price', 'quantity', 'date')
    list_filter   = ('type', 'date')
    search_fields = ('name', 'user__email', 'lot')


@admin.register(PrixDepense)
class PrixDepenseAdmin(admin.ModelAdmin):
    list_display  = ('name', 'type', 'price', 'user')
    search_fields = ('name', 'user__email')


@admin.register(Facture)
class FactureAdmin(admin.ModelAdmin):
    list_display  = ('type', 'user')
    list_filter   = ('type',)
    search_fields = ('user__email',)


@admin.register(Employee)
class EmployeeAdmin(admin.ModelAdmin):
    list_display  = ('nom', 'prenom', 'metier', 'user', 'total_paid', 'created_at')
    search_fields = ('nom', 'prenom', 'user__email')

    def total_paid(self, obj):
        return obj.total_paid
    total_paid.short_description = 'Total Paid (DA)'


@admin.register(SoldLot)
class SoldLotAdmin(admin.ModelAdmin):
    list_display  = ('nom', 'user', 'sold_amount', 'bonus_amount', 'date')
    search_fields = ('nom', 'user__email')
