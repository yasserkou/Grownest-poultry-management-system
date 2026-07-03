from django.contrib import admin
from .models import MarketAd, Favourite


@admin.register(MarketAd)
class MarketAdAdmin(admin.ModelAdmin):
    list_display  = ('title', 'owner', 'quantity', 'price', 'total', 'location', 'date')
    list_filter   = ('date',)
    search_fields = ('title', 'owner__email', 'location')


@admin.register(Favourite)
class FavouriteAdmin(admin.ModelAdmin):
    list_display  = ('buyer', 'ad', 'added_at')
    search_fields = ('buyer__email', 'ad__title')
