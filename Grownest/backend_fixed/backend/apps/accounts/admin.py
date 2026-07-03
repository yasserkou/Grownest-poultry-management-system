from django.contrib import admin
from .models import CustomUser


@admin.register(CustomUser)
class CustomUserAdmin(admin.ModelAdmin):

    list_display = (
        'email',
        'name',
        'phone',
        'role',
        'is_active',
        'is_approved',
        'created_at'
    )

    list_filter = (
        'role',
        'is_active',
        'is_approved',
        'created_at'
    )

    search_fields = ('email', 'name', 'phone')

    ordering = ('-created_at',)

    fieldsets = (
        ('information de compte', {
            'fields': ('email', 'password')
        }),
        ('information personnelle', {
            'fields': ('name', 'phone')
        }),
        ('accès', {
            'fields': ('role', 'is_active', 'is_approved', 'is_staff', 'is_superuser')
        }),
        ('date', {
            'fields': ('created_at',)
        }),
    )

    readonly_fields = ('created_at',)

    #  Actions 
    actions = [
        'approve_eleveurs',
        'reject_users',
        'activate_users',
        'deactivate_users'
    ]

    # accept
    def approve_eleveurs(self, request, queryset):
        updated = queryset.filter(role='eleveur').update(
            is_active=True,
            is_approved=True
        )
        self.message_user(request, f" Le compte a été accepté. {updated} eleveur.")

    approve_eleveurs.short_description = " accepte  Eleveurs"

    # refue
    def reject_users(self, request, queryset):
        queryset = queryset.exclude(role='admin')
        updated = queryset.update(
            is_active=False,
            is_approved=False
        )
        self.message_user(request, f"Le compte a été refusé  {updated} .")

    reject_users.short_description = " Le compte est refusé."

    # 🔓 Activer le compte
    def activate_users(self, request, queryset):
        queryset = queryset.exclude(role='admin')
        updated = queryset.update(is_active=True)
        self.message_user(request, f" Le compte a été activé. {updated} ")

    activate_users.short_description = " Activer le compte"

    # 🔒Désactiver le compte
    def deactivate_users(self, request, queryset):
        queryset = queryset.exclude(role='admin')
        updated = queryset.update(is_active=False)
        self.message_user(request, f"Désactiver le compte .{updated} ")

    deactivate_users.short_description = "Désactiver le compte"



'''# pour fair des permmission admin :

    #admin ne peut pa fair des changement a autre admin 
    def has_change_permission(self, request, obj=None):            
        if obj and obj.role == 'admin':
            return False
        return super().has_change_permission(request, obj)
    #admin ne peut pas delet un admin
    def has_delete_permission(self, request, obj=None):
        if obj and obj.role == 'admin':
            return False
        return super().has_delete_permission(request, obj) 
        
        '''