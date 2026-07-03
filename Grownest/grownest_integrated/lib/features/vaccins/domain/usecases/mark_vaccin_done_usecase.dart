import '../entities/vaccin_entity.dart';
import '../repositories/vaccins_repository.dart';

class MarkVaccinDoneParams {
  final List<VaccinEntity> vaccins;
  final String             vaccinId;
  const MarkVaccinDoneParams({required this.vaccins, required this.vaccinId});
}

class MarkVaccinDoneUseCase {
  final VaccinsRepository _repository;
  const MarkVaccinDoneUseCase(this._repository);

  Future<List<VaccinEntity>> call(MarkVaccinDoneParams params) async {
    final updated = params.vaccins.map((v) => v.id != params.vaccinId
        ? v
        : v.copyWith(
            isDone:   true,
            dateDone: DateTime.now().toIso8601String(),
          )).toList();
    await _repository.saveVaccins(updated);
    return updated;
  }
}
