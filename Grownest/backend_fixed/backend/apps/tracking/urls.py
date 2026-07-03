from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import (
    BreedTypeViewSet,
    VaccinationTemplateViewSet,
    HangarViewSet,
    LotViewSet,
    VaccinRecordViewSet,
    FeedStockViewSet,
)

router = DefaultRouter()
router.register(r'breed-types',           BreedTypeViewSet,           basename='breed-type')
router.register(r'vaccination-templates', VaccinationTemplateViewSet, basename='vaccination-template')
router.register(r'hangars',               HangarViewSet,              basename='hangar')
router.register(r'lots',                  LotViewSet,                 basename='lot')
router.register(r'vaccins',               VaccinRecordViewSet,        basename='vaccin')
router.register(r'feed',                  FeedStockViewSet,           basename='feed')

urlpatterns = [
    path('', include(router.urls)),
]
