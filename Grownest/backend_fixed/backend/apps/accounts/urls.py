from django.urls import path
from .views import AdminDashboardView, EleveurDashboardView, ClientDashboardView, MeView, UsersListView

urlpatterns = [
    path('me/',              MeView.as_view(),           name='me'),
    path('admin/dashboard/', AdminDashboardView.as_view(), name='admin-dashboard'),
    path('eleveur/dashboard/', EleveurDashboardView.as_view(), name='eleveur-dashboard'),
    path('client/dashboard/', ClientDashboardView.as_view(), name='client-dashboard'),
    path('users/', UsersListView.as_view(), name='users-list'),
]