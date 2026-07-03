from djoser.serializers import UserCreateSerializer, UserSerializer
from rest_framework import serializers
from .models import CustomUser


class CustomUserCreateSerializer(UserCreateSerializer):
    class Meta(UserCreateSerializer.Meta):
        model  = CustomUser
        fields = ('id', 'email', 'password', 'name', 'role', 'phone')

    def create(self, validated_data):
        role = validated_data.get('role', CustomUser.Role.CLIENT)

        if role == CustomUser.Role.ADMIN:
            raise serializers.ValidationError("pas de creation admin")

        user = CustomUser.objects.create_user(**validated_data)

        if role == CustomUser.Role.CLIENT:
            user.is_active   = True
            user.is_approved = True
        elif role == CustomUser.Role.ELEVEUR:
            user.is_active   = True
            user.is_approved = False

        user.save()
        return user


class CustomUserSerializer(UserSerializer):
    class Meta(UserSerializer.Meta):
        model  = CustomUser
        fields = ('id', 'email', 'name', 'role', 'phone', 'created_at')