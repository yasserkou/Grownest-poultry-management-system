import '../models/poulet_model.dart';

class PouletMapper {
  PouletMapper._();

  static Map<String, dynamic> toRaw(PouletModel model) => model.toMap();

  static PouletModel fromRaw(Map<String, dynamic> map) =>
      PouletModel.fromMap(map);

  static List<Map<String, dynamic>> toRawList(List<PouletModel> models) =>
      models.map(toRaw).toList();

  static List<PouletModel> fromRawList(List<Map<String, dynamic>> list) =>
      list.map(fromRaw).toList();
}
