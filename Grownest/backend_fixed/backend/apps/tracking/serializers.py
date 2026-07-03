from rest_framework import serializers
from .models import BreedType, VaccinationTemplate, Hangar, Lot, VaccinRecord, FeedStock


# ─────────────────────────────────────────────
# BreedType
# ─────────────────────────────────────────────

class BreedTypeSerializer(serializers.ModelSerializer):
    class Meta:
        model  = BreedType
        fields = ('id', 'name', 'is_active', 'created_at')
        read_only_fields = ('id', 'created_at')


# ─────────────────────────────────────────────
# VaccinationTemplate
# ─────────────────────────────────────────────

class VaccinationTemplateSerializer(serializers.ModelSerializer):
    class Meta:
        model  = VaccinationTemplate
        fields = ('id', 'name', 'scheduled_day', 'is_active')
        read_only_fields = ('id',)


# ─────────────────────────────────────────────
# Hangar
# ─────────────────────────────────────────────

class HangarSerializer(serializers.ModelSerializer):
    occupes           = serializers.IntegerField(read_only=True)
    places_libres     = serializers.IntegerField(read_only=True)
    est_plein_capacite = serializers.BooleanField(read_only=True)

    class Meta:
        model  = Hangar
        fields = ('id', 'nom', 'capacite', 'is_full',
                  'occupes', 'places_libres', 'est_plein_capacite',
                  'created_at')
        read_only_fields = ('id', 'is_full', 'occupes', 'places_libres',
                            'est_plein_capacite', 'created_at')

    def validate_capacite(self, value):
        if value <= 0:
            raise serializers.ValidationError(
                "La capacité doit être supérieure à 0."
            )
        return value


# ─────────────────────────────────────────────
# VaccinRecord
# ─────────────────────────────────────────────

class VaccinRecordSerializer(serializers.ModelSerializer):
    vaccin_id = serializers.ReadOnlyField()   # Flutter composite ID

    class Meta:
        model  = VaccinRecord
        fields = (
            'id', 'vaccin_id',
            'lot', 'name', 'scheduled_day',
            'is_done', 'is_deleted', 'date_done',
        )
        read_only_fields = ('id', 'vaccin_id', 'lot', 'name', 'scheduled_day')


class VaccinMarkDoneSerializer(serializers.Serializer):
    date_done = serializers.DateField(required=False)


# ─────────────────────────────────────────────
# FeedStock
# ─────────────────────────────────────────────

class FeedStockSerializer(serializers.ModelSerializer):
    remaining = serializers.ReadOnlyField()
    is_empty  = serializers.ReadOnlyField()

    class Meta:
        model  = FeedStock
        fields = (
            'id', 'lot', 'feed_type',
            'quantity', 'consumed', 'price', 'date',
            'remaining', 'is_empty',
        )
        read_only_fields = ('id', 'remaining', 'is_empty')


class FeedConsumeSerializer(serializers.Serializer):
    amount = serializers.DecimalField(max_digits=10, decimal_places=3, min_value=0)


# ─────────────────────────────────────────────
# Lot  (full + nested)
# ─────────────────────────────────────────────

class LotSerializer(serializers.ModelSerializer):
    restants        = serializers.ReadOnlyField()
    mort_percentage = serializers.ReadOnlyField()
    jour            = serializers.ReadOnlyField()
    breed_name      = serializers.SerializerMethodField()
    hangar_nom      = serializers.SerializerMethodField()

    class Meta:
        model  = Lot
        fields = (
            'id', 'nom', 'nombre', 'morts', 'sold', 'bonus',
            'sold_amount', 'bonus_amount', 'prix_achat',
            'date', 'created_at',
            'hangar', 'hangar_nom',
            'breed', 'breed_name',
            'restants', 'mort_percentage', 'jour',
        )
        read_only_fields = ('id', 'created_at', 'restants', 'mort_percentage', 'jour')

    def get_breed_name(self, obj):
        return obj.breed.name if obj.breed else None

    def get_hangar_nom(self, obj):
        return obj.hangar.nom if obj.hangar else None

    def validate_nombre(self, value):
        if value <= 0:
            raise serializers.ValidationError("Initial count must be greater than 0.")
        return value

    def validate(self, attrs):
        hangar = attrs.get('hangar') or (self.instance.hangar if self.instance else None)
        nombre = attrs.get('nombre', self.instance.nombre if self.instance else 0)

        # hangar obligatoire à la création
        if hangar is None and not self.instance:
            raise serializers.ValidationError(
                {'hangar': 'Un hangar est obligatoire pour créer un lot.'}
            )

        if hangar is not None:
            exclude_id = self.instance.pk if self.instance else None
            if not hangar.peut_accueillir(nombre, exclude_lot_id=exclude_id):
                raise serializers.ValidationError({
                    'nombre': (
                        f"Le hangar '{hangar.nom}' ne peut pas accueillir {nombre} poulets. "
                        f"Places libres\u00a0: {hangar.places_libres} / {hangar.capacite}."
                    )
                })
        return attrs


class LotWithFeedsSerializer(LotSerializer):
    """Used for full lot detail — includes nested feed stocks and vaccins."""
    feed_stocks = FeedStockSerializer(many=True, read_only=True)
    vaccins     = VaccinRecordSerializer(many=True, read_only=True)

    class Meta(LotSerializer.Meta):
        fields = LotSerializer.Meta.fields + ('feed_stocks', 'vaccins')


class MortalityInputSerializer(serializers.Serializer):
    morts_today = serializers.IntegerField(min_value=1)
    reason      = serializers.CharField(
        max_length=255, required=False, allow_blank=True,
        default="Mortality recorded"
    )
