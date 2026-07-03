from django.contrib.auth.models import AbstractBaseUser, BaseUserManager, PermissionsMixin
from django.db import models

class UserManager(BaseUserManager):
    def create_user(self, email, password=None, **extra_fields):
        if not email:
            raise ValueError("Email is required")
        email = self.normalize_email(email)
        user = self.model(email=email, **extra_fields)
        user.set_password(password)
        user.save(using=self._db)
        return user

    def create_superuser(self, email, password=None, **extra_fields):
        extra_fields.setdefault('is_staff', True)
        extra_fields.setdefault('is_superuser', True)
        extra_fields.setdefault('role', CustomUser.Role.ADMIN)
        extra_fields.setdefault('is_active', True)
        extra_fields.setdefault('is_approved', True)
        return self.create_user(email, password, **extra_fields)


class CustomUser(AbstractBaseUser, PermissionsMixin):
    class Role(models.TextChoices):
        ADMIN   = 'admin',   'Admin'
        ELEVEUR = 'eleveur', 'Éleveur'
        CLIENT  = 'client',  'Client'

    email      = models.EmailField(unique=True)
    name  = models.CharField(max_length=100, blank=True, default='')
    role       = models.CharField(max_length=10, choices=Role.choices, default=Role.CLIENT)
    phone = models.CharField(max_length=20, blank=True, default="")
    is_active  = models.BooleanField(default=True)
    is_staff   = models.BooleanField(default=False)
  
    is_approved = models.BooleanField(default=False) 
    created_at = models.DateTimeField(auto_now_add=True)

    objects = UserManager()

    USERNAME_FIELD  = 'email'
    REQUIRED_FIELDS = []

    def __str__(self):
        return f"{self.email} ({self.role})"

    # ---- Proxy helpers ----
    @property
    def is_admin(self):   return self.role == self.Role.ADMIN
    @property
    def is_eleveur(self): return self.role == self.Role.ELEVEUR
    @property
    def is_client(self):  return self.role == self.Role.CLIENT