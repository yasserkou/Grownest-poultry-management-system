import '../entities/vaccin_entity.dart';
import '../repositories/vaccins_repository.dart';

class DeleteVaccinsParams {
  final List<VaccinEntity> vaccins;
  final Set<String>        idsToDelete;
  const DeleteVaccinsParams({required this.vaccins, required this.idsToDelete});
}

class DeleteVaccinsUseCase {
  final VaccinsRepository _repository;
  const DeleteVaccinsUseCase(this._repository);

  Future<List<VaccinEntity>> call(DeleteVaccinsParams params) async {
    final fullUpdated = params.vaccins
        .map((v) => params.idsToDelete.contains(v.id)
            ? v.copyWith(isDeleted: true)
            : v)
        .toList();
    await _repository.saveVaccins(fullUpdated);
    return fullUpdated.where((v) => !v.isDeleted).toList();
  }
}
