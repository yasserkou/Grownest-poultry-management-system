from django.conf import settings
from django.core.exceptions import ValidationError
from django.db import models
from django.db.models import Sum
from django.utils import timezone


# ─────────────────────────────────────────────
# BreedType  (global, admin-managed)
# ─────────────────────────────────────────────

class BreedType(models.Model):
    name       = models.CharField(max_length=100, unique=True)
    is_active  = models.BooleanField(default=True)
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['name']

    def __str__(self):
        return self.name


# ─────────────────────────────────────────────
# VaccinationTemplate  (admin-managed schedule)
# ─────────────────────────────────────────────

class VaccinationTemplate(models.Model):
    name          = models.CharField(max_length=100)
    scheduled_day = models.PositiveIntegerField(
        help_text="Days after lot start date when vaccine should be administered."
    )
    is_active     = models.BooleanField(
        default=True,
        help_text="Only active templates are applied to new lots."
    )

    class Meta:
        ordering = ['scheduled_day']
        unique_together = [('name', 'scheduled_day')]

    def __str__(self):
        return f"Day {self.scheduled_day}: {self.name}"


# ─────────────────────────────────────────────
# Hangar  (shed / enclosure per user)
# ─────────────────────────────────────────────

class Hangar(models.Model):
    user       = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='hangars'
    )
    nom        = models.CharField(max_length=100)
    capacite   = models.PositiveIntegerField(
        help_text="Maximum number of chickens this hangar can hold."
    )
    is_full    = models.BooleanField(
        default=False,
        help_text="Set to True when all lots are sold (manual flag via mark-full/clear)."
    )
    created_at = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['nom']

    def __str__(self):
        return f"{self.nom} ({self.occupes}/{self.capacite})"

    # ── Computed capacity helpers ─────────────────────────────

    @property
    def occupes(self):
        """Total chickens currently in active lots of this hangar."""
        result = self.lots.aggregate(total=Sum('nombre'))['total']
        return result or 0

    @property
    def places_libres(self):
        """Free spots remaining."""
        return max(0, self.capacite - self.occupes)

    @property
    def est_plein_capacite(self):
        """True when capacity is reached based on lot totals."""
        return self.occupes >= self.capacite

    def peut_accueillir(self, nombre_poulets, exclude_lot_id=None):
        """
        Returns True if the hangar can accept `nombre_poulets` more chickens.
        Pass exclude_lot_id when updating an existing lot so its current
        nombre is not counted twice.
        """
        qs = self.lots.all()
        if exclude_lot_id:
            qs = qs.exclude(pk=exclude_lot_id)
        current = qs.aggregate(total=Sum('nombre'))['total'] or 0
        return (current + nombre_poulets) <= self.capacite


# ─────────────────────────────────────────────
# Lot  (chicken batch / flock)
# ─────────────────────────────────────────────

class Lot(models.Model):
    user         = models.ForeignKey(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='lots'
    )
    hangar       = models.ForeignKey(
        Hangar,
        on_delete=models.PROTECT,   # empêche suppression hangar avec lots actifs
        null=False,
        related_name='lots'
    )
    breed        = models.ForeignKey(
        BreedType,
        on_delete=models.SET_NULL,
        null=True, blank=True,
        related_name='lots'
    )

    nom          = models.CharField(max_length=100)
    nombre       = models.PositiveIntegerField(help_text="Initial count of chicks")
    morts        = models.PositiveIntegerField(default=0, help_text="Cumulative deaths")
    sold         = models.PositiveIntegerField(default=0)
    bonus        = models.PositiveIntegerField(default=0)
    sold_amount  = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    bonus_amount = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    prix_achat   = models.DecimalField(
        max_digits=12, decimal_places=2, default=0,
        help_text="Purchase price per chick (for expense tracking)"
    )
    date         = models.DateField(help_text="Lot start date (chick arrival)")
    created_at   = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['-date']

    def __str__(self):
        return f"{self.nom} ({self.user.email})"

    def clean(self):
        """Validate hangar capacity before saving."""
        if self.hangar_id is not None:
            hangar = self.hangar
            if not hangar.peut_accueillir(self.nombre, exclude_lot_id=self.pk):
                raise ValidationError(
                    f"Le hangar '{hangar.nom}' ne peut pas accueillir {self.nombre} "
                    f"poulets supplémentaires (places libres: {hangar.places_libres})."
                )

    def save(self, *args, **kwargs):
        self.full_clean()
        super().save(*args, **kwargs)

    # ── Computed properties ───────────────────
    @property
    def restants(self):
        return max(self.nombre - self.morts, 0)

    @property
    def mort_percentage(self):
        if self.nombre == 0:
            return 0.0
        return round((self.morts / self.nombre) * 100, 2)

    @property
    def jour(self):
        """Days elapsed since lot start date."""
        delta = timezone.now().date() - self.date
        return delta.days


# ─────────────────────────────────────────────
# VaccinRecord  (per-lot vaccination records)
# ─────────────────────────────────────────────

class VaccinRecord(models.Model):
    lot           = models.ForeignKey(
        Lot,
        on_delete=models.CASCADE,
        related_name='vaccins'
    )
    template      = models.ForeignKey(
        VaccinationTemplate,
        on_delete=models.SET_NULL,
        null=True, blank=True,
        related_name='records'
    )
    name          = models.CharField(max_length=100)
    scheduled_day = models.PositiveIntegerField()
    is_done       = models.BooleanField(default=False)
    is_deleted    = models.BooleanField(default=False)  # soft delete
    date_done     = models.DateField(null=True, blank=True)

    class Meta:
        ordering = ['scheduled_day']
        # Enforce one record per lot per template day
        unique_together = [('lot', 'scheduled_day')]

    def __str__(self):
        status = 'done' if self.is_done else 'pending'
        return f"{self.lot.nom} | Day {self.scheduled_day}: {self.name} ({status})"

    @property
    def vaccin_id(self):
        """Flutter-compatible composite ID: {lotNom}_{scheduledDay}"""
        return f"{self.lot.nom}_{self.scheduled_day}"


# ─────────────────────────────────────────────
# FeedStock  (alimentation / feed per lot)
# ─────────────────────────────────────────────

class FeedStock(models.Model):
    lot        = models.ForeignKey(
        Lot,
        on_delete=models.CASCADE,
        related_name='feed_stocks'
    )
    feed_type  = models.CharField(max_length=100, help_text="Feed brand/type name")
    quantity   = models.DecimalField(max_digits=10, decimal_places=3, default=0)
    consumed   = models.DecimalField(max_digits=10, decimal_places=3, default=0)
    price      = models.DecimalField(max_digits=10, decimal_places=2, default=0)
    date       = models.DateTimeField(default=timezone.now)

    class Meta:
        ordering = ['-date']

    def __str__(self):
        return f"{self.lot.nom} | {self.feed_type}: {self.quantity}kg"

    @property
    def remaining(self):
        return max(float(self.quantity) - float(self.consumed), 0)

    @property
    def is_empty(self):
        return self.remaining <= 0
