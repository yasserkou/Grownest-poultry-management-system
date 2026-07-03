from django.contrib import admin
from django.urls import path, include
from django.conf import settings
from django.conf.urls.static import static

urlpatterns = [
    # Admin panel
    path('admin/', admin.site.urls),

    # Auth: Djoser (register, login, logout, set_password, reset_password)
    path('api/auth/', include('djoser.urls')),
    path('api/auth/', include('djoser.urls.jwt')),

    # Epic 1 — Accounts
    path('api/accounts/', include('apps.accounts.urls')),

    # Epic 2 — Tracking
    path('api/tracking/', include('apps.tracking.urls')),

    # Epic 3 — Alerts
    path('api/alert/', include('apps.alert.urls')),

    # Epic 4 — Finance
    path('api/finance/', include('apps.finance.urls')),

    # Epic 5 — Market
    path('api/market/', include('apps.market.urls')),
]

# Serve media files in development
if settings.DEBUG:
    urlpatterns += static(settings.MEDIA_URL, document_root=settings.MEDIA_ROOT)
