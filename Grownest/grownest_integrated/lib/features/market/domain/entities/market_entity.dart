class MarketEntity {
  final String  id;
  final String  title;
  final double  quantity;
  final double  price;
  final double  total;
  final String  date;
  final String  ownerId;
  final String? imagePath;
  final String? location;
  final String? phone;
  final bool    isFav;
  final double? lat;
  final double? lng;

  const MarketEntity({
    required this.id,
    required this.title,
    required this.quantity,
    required this.price,
    required this.total,
    required this.date,
    required this.ownerId,
    this.imagePath,
    this.location,
    this.phone,
    this.isFav = false,
    this.lat,
    this.lng,
  });

  MarketEntity copyWith({
    String?  id,       String? title,   double? quantity,
    double?  price,    double? total,   String? date,
    String?  ownerId,  String? imagePath, String? location,
    String?  phone,    bool?   isFav,   double? lat, double? lng,
  }) =>
      MarketEntity(
        id:        id        ?? this.id,
        title:     title     ?? this.title,
        quantity:  quantity  ?? this.quantity,
        price:     price     ?? this.price,
        total:     total     ?? this.total,
        date:      date      ?? this.date,
        ownerId:   ownerId   ?? this.ownerId,
        imagePath: imagePath ?? this.imagePath,
        location:  location  ?? this.location,
        phone:     phone     ?? this.phone,
        isFav:     isFav     ?? this.isFav,
        lat:       lat       ?? this.lat,
        lng:       lng       ?? this.lng,
      );

  Map<String, dynamic> toMap() => {
        'id':        id,       'title':    title,
        'quantity':  quantity, 'price':    price,
        'total':     total,    'date':     date,
        'ownerId':   ownerId,
        if (imagePath != null) 'imagePath': imagePath,
        if (location  != null) 'location':  location,
        if (phone     != null) 'phone':     phone,
        'isFav': isFav,
        if (lat != null) 'lat': lat,
        if (lng != null) 'lng': lng,
      };

  factory MarketEntity.fromMap(Map<String, dynamic> m) => MarketEntity(
        id:        m['id']?.toString()       ?? '',
        title:     m['title']?.toString()    ?? '',
        quantity:  (m['quantity'] as num?)?.toDouble() ?? 0,
        price:     (m['price']    as num?)?.toDouble() ?? 0,
        total:     (m['total']    as num?)?.toDouble() ?? 0,
        date:      m['date']?.toString()     ?? '',
        ownerId:   m['ownerId']?.toString()  ?? '',
        imagePath: m['imagePath']?.toString(),
        location:  m['location']?.toString(),
        phone:     m['phone']?.toString(),
        isFav:     m['isFav'] == true,
        lat:       (m['lat'] as num?)?.toDouble(),
        lng:       (m['lng'] as num?)?.toDouble(),
      );
}
