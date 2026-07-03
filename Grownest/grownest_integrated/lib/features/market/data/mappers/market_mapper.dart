import '../../domain/entities/vente.dart';
import '../models/vente_model.dart';

class MarketMapper {
  MarketMapper._();

  static MarketVente toEntity(VenteModel m) => MarketVente(
        id: m.id,
        title: m.title,
        quantity: m.quantity,
        price: m.price,
        total: m.total,
        date: m.date,
        ownerId: m.ownerId,
        imagePath: m.imagePath,
        location: m.location,
        phone: m.phone,
        isFav: m.isFav,
        lat: m.lat,
        lng: m.lng,
      );

  static MarketVente fromMap(Map<String, dynamic> map) =>
      toEntity(VenteModel.fromMap(map));
}
