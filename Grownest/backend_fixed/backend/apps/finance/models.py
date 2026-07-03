from django.conf import settings
from django.db import models
from django.utils import timezone


class FinanceLedger(models.Model):
    user    = models.OneToOneField(
        settings.AUTH_USER_MODEL,
        on_delete=models.CASCADE,
        related_name='finance_ledger'
    )
    revenue = models.DecimalField(max_digits=14, decimal_places=2, default=0)
    loss    = models.DecimalField(max_digits=14, decimal_places=2, default=0)

    def __str__(self):
        return f"Ledger({self.user.email}) | revenue={self.revenue} loss={self.loss}"

    @property
    def profit(self):
        return float(self.revenue) - float(self.loss)


class Vente(models.Model):
    user     = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='ventes'
    )
    lot_nom  = models.CharField(max_length=100)
    quantity = models.PositiveIntegerField()
    price    = models.DecimalField(max_digits=12, decimal_places=2)
    total    = models.DecimalField(max_digits=12, decimal_places=2)
    date     = models.DateTimeField(default=timezone.now)

    class Meta:
        ordering = ['-date']

    def __str__(self):
        return f"Vente: {self.lot_nom} x{self.quantity} = {self.total} DA"

    def save(self, *args, **kwargs):
        if not self.total:
            self.total = float(self.price) * self.quantity
        super().save(*args, **kwargs)


class Depense(models.Model):
    user     = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='depenses'
    )
    type     = models.CharField(max_length=100)
    name     = models.CharField(max_length=200)
    lot      = models.CharField(max_length=100, blank=True, default='')
    price    = models.DecimalField(max_digits=12, decimal_places=2)
    quantity = models.DecimalField(max_digits=10, decimal_places=3, default=1)
    date     = models.DateTimeField(default=timezone.now)

    class Meta:
        ordering = ['-date']

    def __str__(self):
        return f"Depense: {self.name} — {self.price} DA"

    @property
    def total(self):
        return float(self.price) * float(self.quantity)


class PrixDepense(models.Model):
    user  = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='prix_depenses'
    )
    name  = models.CharField(max_length=200)
    type  = models.CharField(max_length=100)
    price = models.DecimalField(max_digits=12, decimal_places=2)
    date  = models.DateTimeField(default=timezone.now)

    class Meta:
        ordering = ['-date']


class Facture(models.Model):
    class Type(models.TextChoices):
        EAU         = 'Eau',         'Eau'
        GAZ         = 'Gaz',         'Gaz'
        ELECTRICITE = 'Electricite', 'Electricite'

    user          = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='factures'
    )
    type          = models.CharField(max_length=20, choices=Type.choices)
    history       = models.JSONField(default=list)
    history_stack = models.JSONField(default=list)

    class Meta:
        unique_together = [('user', 'type')]
        ordering        = ['type']

    def __str__(self):
        return f"Facture {self.type} ({self.user.email})"

    def add_entry(self, amount, date=None):
        entry = {"amount": float(amount), "date": date or timezone.now().isoformat()}
        self.history.append(entry)
        self.save(update_fields=['history'])
        return entry

    def undo_last_entry(self):
        if not self.history:
            return None
        last = self.history.pop()
        self.history_stack.append(last)
        self.save(update_fields=['history', 'history_stack'])
        return last

    def reset(self):
        self.history = []
        self.history_stack = []
        self.save(update_fields=['history', 'history_stack'])


class Employee(models.Model):
    user          = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='employees'
    )
    nom           = models.CharField(max_length=100)
    prenom        = models.CharField(max_length=100)
    metier        = models.CharField(max_length=100)
    history       = models.JSONField(default=list)
    history_stack = models.JSONField(default=list)
    created_at    = models.DateTimeField(auto_now_add=True)

    class Meta:
        ordering = ['nom', 'prenom']

    def __str__(self):
        return f"{self.prenom} {self.nom} — {self.metier}"

    def add_salary(self, amount, date=None):
        entry = {"amount": float(amount), "date": date or timezone.now().isoformat()}
        self.history.append(entry)
        self.save(update_fields=['history'])
        return entry

    def undo_last_salary(self):
        if not self.history:
            return None
        last = self.history.pop()
        self.history_stack.append(last)
        self.save(update_fields=['history', 'history_stack'])
        return last

    @property
    def total_paid(self):
        return sum(e.get('amount', 0) for e in self.history)


class SoldLot(models.Model):
    user         = models.ForeignKey(
        settings.AUTH_USER_MODEL, on_delete=models.CASCADE, related_name='sold_lots'
    )
    nom          = models.CharField(max_length=100)
    sold_amount  = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    bonus_amount = models.DecimalField(max_digits=12, decimal_places=2, default=0)
    date         = models.DateTimeField(default=timezone.now)

    class Meta:
        ordering = ['-date']

    def __str__(self):
        return f"Sold: {self.nom} — {self.sold_amount} DA"
