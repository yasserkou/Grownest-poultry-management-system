import '../entities/vaccin_entity.dart';

abstract class VaccinsRepository {
  // async: VaccinsLocalDS.loadAll() awaits PouletLocalDS.loadLots() first
  Future<List<VaccinEntity>> getVaccins();
  Future<void> saveVaccins(List<VaccinEntity> vaccins);
}
