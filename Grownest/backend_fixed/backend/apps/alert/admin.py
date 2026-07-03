from django.contrib import admin
from .models import Alert

@admin.register(Alert)
class AlertAdmin(admin.ModelAdmin):
    list_display  = ('type', 'lot', 'user', 'reason', 'number', 'date')
    list_filter   = ('type', 'date')
    search_fields = ('lot', 'reason', 'user__email')
    ordering      = ('-date',)
