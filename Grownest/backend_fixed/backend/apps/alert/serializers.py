from rest_framework import serializers
from .models import Alert


class AlertSerializer(serializers.ModelSerializer):
    class Meta:
        model  = Alert
        fields = (
            'id', 'type', 'lot', 'reason', 'date',
            # alimentation
            'food', 'quantity',
            # mortality
            'number',
            # vaccin
            'vaccin_name', 'scheduled_day',
        )
        read_only_fields = ('id',)

    def validate_type(self, value):
        if value not in Alert.Type.values:
            raise serializers.ValidationError(
                f"Invalid type. Must be one of: {Alert.Type.values}"
            )
        return value
