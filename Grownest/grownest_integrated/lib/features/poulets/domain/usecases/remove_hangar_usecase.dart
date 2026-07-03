import '../repositories/hangar_repository.dart';

class RemoveHangarUseCase {
  final HangarRepository _repo;
  const RemoveHangarUseCase(this._repo);

  Future<void> call(String id) => _repo.removeHangar(id);
}
