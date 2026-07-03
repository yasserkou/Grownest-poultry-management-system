import '../repositories/hangar_repository.dart';

class ClearHangarUseCase {
  final HangarRepository _repo;
  const ClearHangarUseCase(this._repo);

  Future<void> call(String id) => _repo.clearHangar(id);
}
