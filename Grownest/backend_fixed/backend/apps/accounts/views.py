from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework.permissions import IsAuthenticated
from .permissions import IsAdmin, IsEleveur, IsClient

from .models import CustomUser
from .serializers import CustomUserSerializer


class AdminDashboardView(APIView):
    permission_classes = [IsAuthenticated, IsAdmin]

    def get(self, request):
        return Response({"message": f"Bienvenue Admin : {request.user.email}"})


class EleveurDashboardView(APIView):
    permission_classes = [IsAuthenticated, IsEleveur]

    def get(self, request):
        return Response({"message": f"Bienvenue Éleveur : {request.user.email}"})


class ClientDashboardView(APIView):
    permission_classes = [IsAuthenticated, IsClient]

    def get(self, request):
        return Response({"message": f"Bienvenue Client : {request.user.email}"})


class MeView(APIView):
    permission_classes = [IsAuthenticated]

    def get(self, request):
        user = request.user
        return Response({
            "id":         user.id,
            "email":      user.email,
            "name": user.name,
            "role":       user.role,
            "phone":  user.phone,
             "is_active": user.is_active,
            "is_approved": user.is_approved,
        })
    




class UsersListView(APIView):

    permission_classes = [IsAuthenticated, IsAdmin]

    def get(self, request):

        users = CustomUser.objects.all()

        serializer = CustomUserSerializer(users, many=True)

        return Response(serializer.data)