class MarketVente {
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

  const MarketVente({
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

  MarketVente copyWith({bool? isFav}) => MarketVente(
        id: id,
        title: title,
        quantity: quantity,
        price: price,
        total: total,
        date: date,
        ownerId: ownerId,
        imagePath: imagePath,
        location: location,
        phone: phone,
        isFav: isFav ?? this.isFav,
        lat: lat,
        lng: lng,
      );
}
