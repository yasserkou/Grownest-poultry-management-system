# Migration: add capacite to Hangar model
# Generated manually — 2026-06-20

from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ('tracking', '0001_initial'),
    ]

    operations = [
        migrations.AddField(
            model_name='hangar',
            name='capacite',
            field=models.PositiveIntegerField(
                default=1000,
                help_text='Maximum number of chickens this hangar can hold.'
            ),
            preserve_default=False,
        ),
    ]
