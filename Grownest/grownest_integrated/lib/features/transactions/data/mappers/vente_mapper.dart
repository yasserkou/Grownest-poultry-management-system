import '../models/vente_model.dart';
class VenteMapper {
  VenteMapper._();
  static Map<String, dynamic> toRaw(VenteModel m) => m.toMap();
  static VenteModel fromRaw(Map<String, dynamic> m) => VenteModel.fromMap(m);
}
