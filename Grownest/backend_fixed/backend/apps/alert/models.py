from django.conf import settings
from django.db import models
from django.utils import timezone


class Alert(models.Model):
    class Type(models.TextChoices):
        MORTALITY    = 'mortality',    'Mortality'
        ALIMENTATION = 'alimentation', 'Alimentation'
        VACCIN       = 'vaccin',       'Vaccin'

    user     = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='alerts'
    )
    type     = models.CharField(max_length=20, choices=Type.choices)
    lot      = models.CharField(max_length=100, help_text="Lot name (denormalised for speed)")
    reason   = models.CharField(max_length=255)
    date     = models.DateTimeField(default=timezone.now)

    # Optional fields used by alimentation alerts
    food     = models.CharField(max_length=100, blank=True, null=True)
    quantity = models.DecimalField(max_digits=10, decimal_places=3, null=True, blank=True)

    # Optional field used by mortality alerts
    number   = models.IntegerField(null=True, blank=True)

    # Optional fields used by vaccin alerts
    vaccin_name   = models.CharField(max_length=100, blank=True, null=True)
    scheduled_day = models.IntegerField(null=True, blank=True)

    class Meta:
        ordering = ['-date']

    def __str__(self):
        return f"[{self.type}] {self.lot} — {self.reason}"
