import '../../domain/entities/food.dart';

class FoodModel {
  final String type;
  final double quantity;
  final double consumed;
  final double price;

  const FoodModel({
    required this.type,
    required this.quantity,
    required this.consumed,
    required this.price,
  });

  factory FoodModel.fromMap(Map<String, dynamic> map) => FoodModel(
        type:     map['type']?.toString()              ?? '',
        quantity: (map['quantity'] as num?)?.toDouble() ?? 0,
        consumed: (map['consumed'] as num?)?.toDouble() ?? 0,
        price:    (map['price']    as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toMap() => {
        'type': type, 'quantity': quantity, 'consumed': consumed, 'price': price,
      };

  FoodEntity toEntity() => FoodEntity(
        type: type, quantity: quantity, consumed: consumed, price: price,
      );

  factory FoodModel.fromEntity(FoodEntity e) =>
      FoodModel(type: e.type, quantity: e.quantity, consumed: e.consumed, price: e.price);
}
