class VenteModel {
  final String id;
  final String title;
  final int quantity;
  final double price;
  final double total;
  final String date;
  final String? ownerId;
  final String? imagePath;
  final String? location;
  final String? phone;
  final bool isFav;
  final double? lat;
  final double? lng;

  const VenteModel({
    required this.id,
    required this.title,
    required this.quantity,
    required this.price,
    required this.total,
    required this.date,
    this.ownerId,
    this.imagePath,
    this.location,
    this.phone,
    this.isFav = false,
    this.lat,
    this.lng,
  });

  factory VenteModel.fromMap(Map<String, dynamic> map) => VenteModel(
        id: map['id']?.toString() ?? '',
        title: map['title']?.toString() ?? '',
        quantity: (map['quantity'] as num?)?.toInt() ?? 0,
        price: (map['price'] as num?)?.toDouble() ?? 0,
        total: (map['total'] as num?)?.toDouble() ?? 0,
        date: map['date']?.toString() ?? '',
        ownerId: map['ownerId']?.toString(),
        imagePath: map['imagePath']?.toString(),
        location: map['location']?.toString(),
        phone: map['phone']?.toString(),
        isFav: map['isFav'] == true,
        lat: (map['lat'] as num?)?.toDouble(),
        lng: (map['lng'] as num?)?.toDouble(),
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'quantity': quantity,
        'price': price,
        'total': total,
        'date': date,
        'ownerId': ownerId,
        'imagePath': imagePath,
        'location': location,
        'phone': phone,
        'isFav': isFav,
        'lat': lat,
        'lng': lng,
      };
}
