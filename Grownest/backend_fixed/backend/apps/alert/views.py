from rest_framework import viewsets, status
from rest_framework.decorators import action

from apps.accounts.permissions import IsAdminOrEleveur
from apps.accounts.utils import success_response, created_response, error_response

from .models import Alert
from .serializers import AlertSerializer


class AlertViewSet(viewsets.ModelViewSet):
    permission_classes = [IsAdminOrEleveur]
    serializer_class   = AlertSerializer

    def get_queryset(self):
        qs = Alert.objects.filter(user=self.request.user)

        # Optional filter by type: ?type=mortality or ?type=alimentation
        alert_type = self.request.query_params.get('type')
        if alert_type:
            qs = qs.filter(type=alert_type)

        # Optional filter by lot name: ?lot=Lot1
        lot = self.request.query_params.get('lot')
        if lot:
            qs = qs.filter(lot__icontains=lot)

        return qs

    def list(self, request, *args, **kwargs):
        return success_response(AlertSerializer(self.get_queryset(), many=True).data)

    def retrieve(self, request, *args, **kwargs):
        return success_response(AlertSerializer(self.get_object()).data)

    def create(self, request, *args, **kwargs):
        s = AlertSerializer(data=request.data)
        if s.is_valid():
            s.save(user=request.user)
            return created_response(s.data)
        return error_response(s.errors)

    def destroy(self, request, *args, **kwargs):
        self.get_object().delete()
        return success_response({"message": "Alert deleted."})

    def update(self, request, *args, **kwargs):
        return error_response(
            message="Alerts cannot be modified.",
            status=status.HTTP_405_METHOD_NOT_ALLOWED,
        )

    def partial_update(self, request, *args, **kwargs):
        return self.update(request, *args, **kwargs)

    @action(detail=False, methods=['delete'], url_path='reset')
    def reset(self, request):
        """DELETE /api/alert/alerts/reset/ — clears all alerts for the current user."""
        count, _ = Alert.objects.filter(user=request.user).delete()
        return success_response({"message": f"{count} alert(s) cleared."})
