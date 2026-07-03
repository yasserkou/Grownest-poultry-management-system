from django.db import migrations, models
import django.db.models.deletion


class Migration(migrations.Migration):
    """
    Make Lot.hangar mandatory.

    IMPORTANT: Before running this migration in production, ensure all
    existing lots already have a hangar assigned. If not, assign them one first:

        python manage.py shell
        >>> from apps.tracking.models import Lot, Hangar
        >>> # Check lots without hangar:
        >>> Lot.objects.filter(hangar__isnull=True).count()
        >>> # If > 0, assign a default hangar or handle manually before migrating.
    """

    dependencies = [
        ('tracking', '0002_hangar_capacite'),
    ]

    operations = [
        migrations.AlterField(
            model_name='lot',
            name='hangar',
            field=models.ForeignKey(
                on_delete=django.db.models.deletion.PROTECT,
                related_name='lots',
                to='tracking.hangar',
            ),
        ),
    ]
