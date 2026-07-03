import '../models/factures_model.dart';
class FacturesMapper {
  FacturesMapper._();
  static Map<String, dynamic> toRaw(FacturesModel m) => m.toMap();
  static FacturesModel fromRaw(Map<String, dynamic> m) => FacturesModel.fromMap(m);
}
