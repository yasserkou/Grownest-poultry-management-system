import '../models/depense_model.dart';
class DepenseMapper {
  DepenseMapper._();
  static Map<String, dynamic> toRaw(DepenseModel m) => m.toMap();
  static DepenseModel fromRaw(Map<String, dynamic> m) => DepenseModel.fromMap(m);
}
