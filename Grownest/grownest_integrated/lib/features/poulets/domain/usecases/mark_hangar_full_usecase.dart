import '../repositories/hangar_repository.dart';

class MarkHangarFullUseCase {
  final HangarRepository _repo;
  const MarkHangarFullUseCase(this._repo);

  Future<void> call(String id) => _repo.markFull(id);
}
