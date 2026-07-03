import '../entities/vaccin_entity.dart';
import '../repositories/vaccins_repository.dart';

class GetVaccinsUseCase {
  final VaccinsRepository _repository;
  GetVaccinsUseCase(this._repository);

  Future<List<VaccinEntity>> call() => _repository.getVaccins();
}
