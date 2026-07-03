from django.conf import settings
from django.db import models
from django.utils import timezone


class MarketAd(models.Model):
    owner    = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='market_ads'
    )
    title    = models.CharField(max_length=200)
    quantity = models.PositiveIntegerField()
    price    = models.DecimalField(max_digits=12, decimal_places=2)
    total    = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    location = models.CharField(max_length=255, blank=True, default='')
    phone    = models.CharField(max_length=20, blank=True, default='')
    image    = models.ImageField(upload_to='market_ads/', null=True, blank=True)
    lat      = models.FloatField(null=True, blank=True)
    lng      = models.FloatField(null=True, blank=True)
    date     = models.DateTimeField(default=timezone.now)

    class Meta:
        ordering = ['-date']

    def __str__(self):
        return f"{self.title} — {self.quantity} @ {self.price} DA ({self.owner.email})"

    def save(self, *args, **kwargs):
        # Auto-compute total
        self.total = float(self.price) * self.quantity
        super().save(*args, **kwargs)

    @property
    def image_url(self):
        if self.image:
            return self.image.url
        return None


class Favourite(models.Model):
    buyer = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='favourites'
    )
    ad    = models.ForeignKey(
        MarketAd,
        on_delete=models.CASCADE,
        related_name='favourited_by'
    )
    added_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        unique_together = [('buyer', 'ad')]
        ordering        = ['-added_at']

    def __str__(self):
        return f"{self.buyer.email} ♥ {self.ad.title}"
