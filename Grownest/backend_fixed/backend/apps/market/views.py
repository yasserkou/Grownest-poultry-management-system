from rest_framework import viewsets, status
from rest_framework.decorators import action
from rest_framework.parsers import MultiPartParser, FormParser, JSONParser

from apps.accounts.permissions import IsAdminOrEleveur, IsEleveurOrClient, IsClient
from apps.accounts.utils import success_response, created_response, error_response

from .models import MarketAd, Favourite
from .serializers import MarketAdSerializer, FavouriteSerializer


class MarketAdViewSet(viewsets.ModelViewSet):
    """
    Farmers   → CRUD on own ads.
    Buyers    → Read-only on all ads (with is_fav annotation).
    Both      → Accessible via IsEleveurOrClient.
    """
    serializer_class = MarketAdSerializer
    parser_classes   = [MultiPartParser, FormParser, JSONParser]
    permission_classes = [IsEleveurOrClient]

    def get_queryset(self):
        user = self.request.user
        qs   = MarketAd.objects.select_related('owner').prefetch_related('favourited_by')

        # Farmers see only their own ads when listing; buyers see all
        if self.action == 'list' and user.is_eleveur:
            qs = qs.filter(owner=user)

        # Search by title
        search = self.request.query_params.get('search', '').strip()
        if search:
            qs = qs.filter(title__icontains=search)

        return qs

    def get_serializer_context(self):
        ctx = super().get_serializer_context()
        ctx['request'] = self.request
        return ctx

    def list(self, request, *args, **kwargs):
        return success_response(
            MarketAdSerializer(self.get_queryset(), many=True, context={'request': request}).data
        )

    def retrieve(self, request, *args, **kwargs):
        return success_response(
            MarketAdSerializer(self.get_object(), context={'request': request}).data
        )

    def create(self, request, *args, **kwargs):
        # Only eleveurs can create ads
        if not request.user.is_eleveur:
            return error_response(
                message="Only farmers can create market listings.",
                status=status.HTTP_403_FORBIDDEN,
            )
        s = MarketAdSerializer(data=request.data, context={'request': request})
        if s.is_valid():
            ad = s.save(owner=request.user)
            return created_response(MarketAdSerializer(ad, context={'request': request}).data)
        return error_response(s.errors)

    def update(self, request, *args, **kwargs):
        ad = self.get_object()
        # Only owner or admin can edit
        if not (request.user.is_admin or ad.owner == request.user):
            return error_response(
                message="You can only edit your own listings.",
                status=status.HTTP_403_FORBIDDEN,
            )
        partial = kwargs.pop('partial', False)
        s = MarketAdSerializer(ad, data=request.data, partial=partial, context={'request': request})
        if s.is_valid():
            updated_ad = s.save()
            return success_response(MarketAdSerializer(updated_ad, context={'request': request}).data)
        return error_response(s.errors)

    def destroy(self, request, *args, **kwargs):
        ad = self.get_object()
        if not (request.user.is_admin or ad.owner == request.user):
            return error_response(
                message="You can only delete your own listings.",
                status=status.HTTP_403_FORBIDDEN,
            )
        ad.delete()
        return success_response({"message": "Ad deleted."})

    @action(detail=True, methods=['post'], url_path='toggle-favourite')
    def toggle_favourite(self, request, pk=None):
        """
        POST /api/market/ads/{id}/toggle-favourite/
        Buyers only — adds or removes favourite.
        """
        if not request.user.is_client:
            return error_response(
                message="Only buyers can favourite listings.",
                status=status.HTTP_403_FORBIDDEN,
            )
        ad  = self.get_object()
        fav = Favourite.objects.filter(buyer=request.user, ad=ad).first()
        if fav:
            fav.delete()
            return success_response({"is_fav": False, "message": "Removed from favourites."})
        else:
            Favourite.objects.create(buyer=request.user, ad=ad)
            return success_response({"is_fav": True, "message": "Added to favourites."})


class FavouriteViewSet(viewsets.ReadOnlyModelViewSet):
    """
    GET /api/market/favourites/       — buyer's full favourites list
    GET /api/market/favourites/{id}/  — single favourite
    """
    serializer_class   = FavouriteSerializer
    permission_classes = [IsClient]

    def get_queryset(self):
        return Favourite.objects.filter(buyer=self.request.user).select_related('ad', 'ad__owner')

    def list(self, request, *args, **kwargs):
        return success_response(
            FavouriteSerializer(self.get_queryset(), many=True, context={'request': request}).data
        )

    def retrieve(self, request, *args, **kwargs):
        return success_response(
            FavouriteSerializer(self.get_object(), context={'request': request}).data
        )
