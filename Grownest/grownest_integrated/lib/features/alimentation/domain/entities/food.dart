class FoodEntity {
  final String type;
  final double quantity;
  final double consumed;
  final double price;

  const FoodEntity({
    required this.type,
    required this.quantity,
    required this.consumed,
    required this.price,
  });

  double get remaining => quantity - consumed;
  bool   get isEmpty   => quantity <= 0;

  FoodEntity copyWith({String? type, double? quantity, double? consumed, double? price}) =>
      FoodEntity(
        type:     type     ?? this.type,
        quantity: quantity ?? this.quantity,
        consumed: consumed ?? this.consumed,
        price:    price    ?? this.price,
      );

  Map<String, dynamic> toMap() => {
        'type':     type,
        'quantity': quantity,
        'consumed': consumed,
        'price':    price,
      };

  factory FoodEntity.fromMap(Map<String, dynamic> map) => FoodEntity(
        type:     map['type']?.toString()              ?? '',
        quantity: (map['quantity'] as num?)?.toDouble() ?? 0,
        consumed: (map['consumed'] as num?)?.toDouble() ?? 0,
        price:    (map['price']    as num?)?.toDouble() ?? 0,
      );
}
