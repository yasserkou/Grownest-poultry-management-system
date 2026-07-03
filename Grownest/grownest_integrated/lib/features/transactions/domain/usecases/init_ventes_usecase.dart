import '../repositories/ventes_repository.dart';

class InitVentesUseCase {
  final VentesRepository _repo;
  const InitVentesUseCase(this._repo);

  Future<List<Map<String, dynamic>>> call() => _repo.getVentes();
}
