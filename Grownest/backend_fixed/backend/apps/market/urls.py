from django.urls import path, include
from rest_framework.routers import DefaultRouter
from .views import MarketAdViewSet, FavouriteViewSet

router = DefaultRouter()
router.register(r'ads',        MarketAdViewSet,   basename='market-ad')
router.register(r'favourites', FavouriteViewSet,  basename='favourite')

urlpatterns = [
    path('', include(router.urls)),
]
