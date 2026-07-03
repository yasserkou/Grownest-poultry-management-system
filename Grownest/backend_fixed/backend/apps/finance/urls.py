from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    FinanceLedgerView,
    VenteViewSet,
    DepenseViewSet,
    PrixDepenseViewSet,
    FactureViewSet,
    EmployeeViewSet,
    SoldLotViewSet,
)

router = DefaultRouter()
router.register(r'ventes',        VenteViewSet,       basename='vente')
router.register(r'depenses',      DepenseViewSet,     basename='depense')
router.register(r'prix-depenses', PrixDepenseViewSet, basename='prix-depense')
router.register(r'factures',      FactureViewSet,     basename='facture')
router.register(r'employees',     EmployeeViewSet,    basename='employee')
router.register(r'sold-lots',     SoldLotViewSet,     basename='sold-lot')

urlpatterns = [
    path('ledger/', FinanceLedgerView.as_view(), name='finance-ledger'),
    path('', include(router.urls)),
]
