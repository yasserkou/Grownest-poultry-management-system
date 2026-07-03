from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ('alert', '0001_initial'),
    ]

    operations = [
        # Élargir max_length pour accepter 'vaccin'
        migrations.AlterField(
            model_name='alert',
            name='type',
            field=models.CharField(
                choices=[
                    ('mortality',    'Mortality'),
                    ('alimentation', 'Alimentation'),
                    ('vaccin',       'Vaccin'),
                ],
                max_length=20,
            ),
        ),
        migrations.AddField(
            model_name='alert',
            name='vaccin_name',
            field=models.CharField(blank=True, max_length=100, null=True),
        ),
        migrations.AddField(
            model_name='alert',
            name='scheduled_day',
            field=models.IntegerField(blank=True, null=True),
        ),
    ]
