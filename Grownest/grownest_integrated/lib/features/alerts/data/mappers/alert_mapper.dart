import '../models/alert_model.dart';
import '../../domain/entities/alert.dart';

class AlertMapper {
  const AlertMapper._();

  static AlertEntity fromMap(Map<String, dynamic> m) => AlertEntity(
    id:           m['id']?.toString() ?? '',
    userId:       m['userId']?.toString(),
    type:         m['type']?.toString() ?? '',
    lot:          m['lot']?.toString() ?? '',
    food:         m['food']?.toString(),
    quantity:     (m['quantity'] as num?)?.toDouble(),
    number:       (m['number'] as num?)?.toInt(),
    reason:       m['reason']?.toString() ?? '',
    date:         m['date']?.toString() ?? '',
    vaccinName:   m['vaccinName']?.toString(),
    scheduledDay: (m['scheduledDay'] as num?)?.toInt(),
  );

  static List<AlertEntity> fromMapList(List<Map<String, dynamic>> list) =>
      list.map(fromMap).toList();

  static AlertModel toModel(AlertEntity e) => AlertModel(
    id:           e.id,
    userId:       e.userId,
    type:         e.type,
    lot:          e.lot,
    food:         e.food,
    quantity:     e.quantity,
    number:       e.number,
    reason:       e.reason,
    date:         e.date,
    vaccinName:   e.vaccinName,
    scheduledDay: e.scheduledDay,
  );
}
