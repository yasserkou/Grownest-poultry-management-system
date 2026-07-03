import '../repositories/hangar_repository.dart';

class AddHangarUseCase {
  final HangarRepository _repo;
  const AddHangarUseCase(this._repo);

  Future<Map<String, dynamic>> call(String nom, int capacite) =>
      _repo.addHangar(nom, capacite);
}
