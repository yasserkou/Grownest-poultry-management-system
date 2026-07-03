class DepenseModel {
  final String? id;
  final String type;
  final String name;
  final String lot;
  final double price;
  final double quantity;
  final String date;

  const DepenseModel({
    this.id,
    required this.type,
    required this.name,
    required this.lot,
    required this.price,
    required this.quantity,
    required this.date,
  });

  factory DepenseModel.fromMap(Map<String, dynamic> map) => DepenseModel(
        id: map['id']?.toString(),
        type: map['type']?.toString() ?? '',
        name: map['name']?.toString() ?? '',
        lot: map['lot']?.toString() ?? '',
        price: (map['price'] as num?)?.toDouble() ?? 0,
        quantity: (map['quantity'] as num?)?.toDouble() ?? 0,
        date: map['date']?.toString() ?? '',
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'type': type,
        'name': name,
        'lot': lot,
        'price': price,
        'quantity': quantity,
        'date': date,
      };
}
