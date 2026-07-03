import '../repositories/hangar_repository.dart';

class LoadHangarsUseCase {
  final HangarRepository _repo;
  const LoadHangarsUseCase(this._repo);

  Future<List<Map<String, dynamic>>> call() => _repo.getHangars();
}
