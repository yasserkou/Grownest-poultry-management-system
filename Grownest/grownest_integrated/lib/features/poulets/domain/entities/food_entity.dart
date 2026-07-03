// ── Food Entity (nested in PouletEntity) ─────────────────────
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

  FoodEntity copyWith({double? quantity, double? consumed, double? price}) =>
      FoodEntity(
        type:     type,
        quantity: quantity ?? this.quantity,
        consumed: consumed ?? this.consumed,
        price:    price    ?? this.price,
      );

  bool get isEmpty => quantity <= 0;

  Map<String, dynamic> toMap() => {
        'type':     type,
        'quantity': quantity,
        'consumed': consumed,
        'price':    price,
      };

  factory FoodEntity.fromMap(Map<String, dynamic> m) => FoodEntity(
        type:     m['type']?.toString()       ?? '',
        quantity: (m['quantity'] as num?)?.toDouble() ?? 0,
        consumed: (m['consumed'] as num?)?.toDouble() ?? 0,
        price:    (m['price']    as num?)?.toDouble() ?? 0,
      );
}
