"""
Tracking business logic service layer.
All side effects (alert creation, finance ledger updates) are triggered from here
so views stay thin.
"""
from django.utils import timezone
from .models import VaccinationTemplate, VaccinRecord, Lot, FeedStock


# ─────────────────────────────────────────────
# Vaccination schedule generation
# ─────────────────────────────────────────────

def generate_vaccin_records_for_lot(lot: Lot) -> list:
    """
    Generate VaccinRecord rows for all active VaccinationTemplate entries
    that haven't been created yet for this lot.
    Returns the list of newly created records.
    """
    templates    = VaccinationTemplate.objects.filter(is_active=True)
    existing_ids = set(
        VaccinRecord.objects.filter(lot=lot).values_list('scheduled_day', flat=True)
    )

    created = []
    for template in templates:
        if template.scheduled_day not in existing_ids:
            record = VaccinRecord.objects.create(
                lot           = lot,
                template      = template,
                name          = template.name,
                scheduled_day = template.scheduled_day,
            )
            created.append(record)
    return created


def get_due_vaccins_for_lot(lot: Lot) -> list:
    """
    Return VaccinRecord entries whose scheduled day has arrived
    (today >= lot.date + scheduled_day) and are not yet done/deleted.
    """
    today      = timezone.now().date()
    age_days   = (today - lot.date).days
    return VaccinRecord.objects.filter(
        lot           = lot,
        is_done       = False,
        is_deleted    = False,
        scheduled_day__lte = age_days,
    ).order_by('scheduled_day')


# ─────────────────────────────────────────────
# Mortality
# ─────────────────────────────────────────────

def apply_mortality(lot: Lot, morts_today: int) -> dict:
    """
    Apply mortality to a lot. Clamps to remaining count.
    Returns a dict with updated values and whether an alert should be raised.
    """
    restants  = lot.nombre - lot.morts
    clamped   = min(morts_today, restants)

    lot.morts = lot.morts + clamped
    lot.save(update_fields=['morts'])

    return {
        'lot':           lot,
        'morts_applied': clamped,
        'restants':      lot.restants,
        'mort_percentage': lot.mort_percentage,
    }


# ─────────────────────────────────────────────
# Feed / Alimentation
# ─────────────────────────────────────────────

def consume_feed(feed_stock: FeedStock, amount: float) -> dict:
    """
    Record feed consumption.
    Clamps consumed to max quantity.
    Returns updated feed data and whether stock is depleted.
    """
    new_consumed = float(feed_stock.consumed) + float(amount)
    if new_consumed > float(feed_stock.quantity):
        new_consumed = float(feed_stock.quantity)

    feed_stock.consumed = new_consumed
    feed_stock.save(update_fields=['consumed'])

    return {
        'feed_stock':  feed_stock,
        'depleted':    feed_stock.is_empty,
    }
