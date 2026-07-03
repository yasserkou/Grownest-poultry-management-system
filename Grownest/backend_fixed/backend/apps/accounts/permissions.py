from rest_framework.permissions import BasePermission
from rest_framework.exceptions import PermissionDenied


PENDING_APPROVAL_MESSAGE = "Your account is pending admin approval."


class IsAdmin(BasePermission):
    def has_permission(self, request, view):
        return bool(
            request.user and
            request.user.is_authenticated and
            request.user.is_admin
        )


class IsEleveur(BasePermission):
    """
    Grants access only to approved eleveurs.
    Returns HTTP 403 with a specific message for unapproved ones
    so the Flutter frontend can show the 'Pending Approval' screen.
    """
    message = PENDING_APPROVAL_MESSAGE

    def has_permission(self, request, view):
        user = request.user
        if not (user and user.is_authenticated):
            return False
        if not user.is_eleveur:
            return False
        if not user.is_approved:
            raise PermissionDenied(detail=PENDING_APPROVAL_MESSAGE)
        return True


class IsClient(BasePermission):
    def has_permission(self, request, view):
        return bool(
            request.user and
            request.user.is_authenticated and
            request.user.is_client
        )


class IsAdminOrEleveur(BasePermission):
    """
    Admins always pass.
    Eleveurs must also be approved (raises 403 with message if not).
    """
    message = PENDING_APPROVAL_MESSAGE

    def has_permission(self, request, view):
        user = request.user
        if not (user and user.is_authenticated):
            return False
        if user.is_admin:
            return True
        if user.is_eleveur:
            if not user.is_approved:
                raise PermissionDenied(detail=PENDING_APPROVAL_MESSAGE)
            return True
        return False


class IsEleveurOrClient(BasePermission):
    """
    Used for endpoints accessible to both farmers and buyers (e.g. Market).
    Eleveurs must be approved.
    """
    message = PENDING_APPROVAL_MESSAGE

    def has_permission(self, request, view):
        user = request.user
        if not (user and user.is_authenticated):
            return False
        if user.is_client:
            return True
        if user.is_eleveur:
            if not user.is_approved:
                raise PermissionDenied(detail=PENDING_APPROVAL_MESSAGE)
            return True
        return False


class IsOwnerOrAdmin(BasePermission):
    """Object-level: owner of the object or admin."""
    def has_object_permission(self, request, view, obj):
        user = request.user
        if user.is_admin:
            return True
        owner = getattr(obj, 'user', getattr(obj, 'owner', None))
        return owner == user
