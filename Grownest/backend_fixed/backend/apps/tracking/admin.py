from django.contrib import admin
from .models import BreedType, VaccinationTemplate, Hangar, Lot, VaccinRecord, FeedStock


@admin.register(BreedType)
class BreedTypeAdmin(admin.ModelAdmin):
    list_display  = ('name', 'is_active', 'created_at')
    list_filter   = ('is_active',)
    search_fields = ('name',)


@admin.register(VaccinationTemplate)
class VaccinationTemplateAdmin(admin.ModelAdmin):
    list_display = ('name', 'scheduled_day', 'is_active')
    list_filter  = ('is_active',)
    ordering     = ('scheduled_day',)


@admin.register(Hangar)
class HangarAdmin(admin.ModelAdmin):
    list_display  = ('nom', 'user', 'capacite', 'occupes_display',
                     'places_libres_display', 'is_full', 'created_at')
    list_filter   = ('is_full',)
    search_fields = ('nom', 'user__email')

    @admin.display(description='Occupés')
    def occupes_display(self, obj):
        return obj.occupes

    @admin.display(description='Places libres')
    def places_libres_display(self, obj):
        return obj.places_libres


class VaccinRecordInline(admin.TabularInline):
    model  = VaccinRecord
    extra  = 0
    fields = ('name', 'scheduled_day', 'is_done', 'date_done', 'is_deleted')


class FeedStockInline(admin.TabularInline):
    model  = FeedStock
    extra  = 0
    fields = ('feed_type', 'quantity', 'consumed', 'price', 'date')


@admin.register(Lot)
class LotAdmin(admin.ModelAdmin):
    list_display  = ('nom', 'user', 'nombre', 'morts', 'hangar', 'breed', 'date')
    list_filter   = ('breed', 'date')
    search_fields = ('nom', 'user__email')
    inlines       = [VaccinRecordInline, FeedStockInline]


@admin.register(VaccinRecord)
class VaccinRecordAdmin(admin.ModelAdmin):
    list_display  = ('lot', 'name', 'scheduled_day', 'is_done', 'date_done', 'is_deleted')
    list_filter   = ('is_done', 'is_deleted')
    search_fields = ('lot__nom', 'name')


@admin.register(FeedStock)
class FeedStockAdmin(admin.ModelAdmin):
    list_display  = ('lot', 'feed_type', 'quantity', 'consumed', 'price', 'date')
    search_fields = ('lot__nom', 'feed_type')
