import '../models/vaccin_model.dart';
import '../../domain/entities/vaccin_entity.dart';

// ============================================================
// VACCIN MAPPER — Model ↔ Entity
// Pure static functions. No storage. No Flutter.
// ============================================================

class VaccinMapper {
  const VaccinMapper._();

  static VaccinEntity toEntity(VaccinModel m) => VaccinEntity(
    id:           m.id,
    lotId:        m.lotId,
    name:         m.name,
    scheduledDay: m.scheduledDay,
    isDone:       m.isDone,
    isDeleted:    m.isDeleted,
    dateDone:     m.dateDone,
  );

  static VaccinModel toModel(VaccinEntity e) => VaccinModel(
    id:           e.id,
    lotId:        e.lotId,
    name:         e.name,
    scheduledDay: e.scheduledDay,
    isDone:       e.isDone,
    isDeleted:    e.isDeleted,
    dateDone:     e.dateDone,
  );

  static List<VaccinEntity> toEntityList(List<VaccinModel> list) =>
      list.map(toEntity).toList();

  static List<VaccinModel> toModelList(List<VaccinEntity> list) =>
      list.map(toModel).toList();
}
