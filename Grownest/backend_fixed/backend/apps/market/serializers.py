from rest_framework import serializers
from .models import MarketAd, Favourite


class MarketAdSerializer(serializers.ModelSerializer):
    image_url  = serializers.ReadOnlyField()
    is_fav     = serializers.SerializerMethodField()
    owner_name = serializers.SerializerMethodField()

    class Meta:
        model  = MarketAd
        fields = (
            'id', 'title', 'quantity', 'price', 'total',
            'location', 'phone', 'image', 'image_url',
            'lat', 'lng', 'date',
            'owner', 'owner_name', 'is_fav',
        )
        read_only_fields = ('id', 'owner', 'owner_name', 'total', 'image_url', 'is_fav', 'date')
        # image is write-only in create/update; image_url is the read field
        extra_kwargs = {'image': {'write_only': True, 'required': False}}

    def get_is_fav(self, obj):
        request = self.context.get('request')
        if request and request.user.is_authenticated:
            return Favourite.objects.filter(buyer=request.user, ad=obj).exists()
        return False

    def get_owner_name(self, obj):
        return obj.owner.name or obj.owner.email

    def validate_quantity(self, value):
        if value <= 0:
            raise serializers.ValidationError("Quantity must be greater than 0.")
        return value

    def validate_price(self, value):
        if float(value) <= 0:
            raise serializers.ValidationError("Price must be greater than 0.")
        return value


class FavouriteSerializer(serializers.ModelSerializer):
    ad_detail = MarketAdSerializer(source='ad', read_only=True)

    class Meta:
        model  = Favourite
        fields = ('id', 'ad', 'ad_detail', 'added_at')
        read_only_fields = ('id', 'added_at', 'ad_detail')
