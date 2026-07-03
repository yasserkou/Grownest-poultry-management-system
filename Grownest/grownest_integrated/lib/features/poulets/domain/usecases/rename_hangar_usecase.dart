import '../repositories/hangar_repository.dart';

class RenameHangarUseCase {
  final HangarRepository _repo;
  const RenameHangarUseCase(this._repo);

  Future<void> call(String id, String newNom) =>
      _repo.renameHangar(id, newNom);
}
