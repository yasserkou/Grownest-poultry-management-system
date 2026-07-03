import '../repositories/ventes_repository.dart';

class GetVentesUseCase {
  final VentesRepository _repo;
  const GetVentesUseCase(this._repo);
  Future<List<Map<String, dynamic>>> call() => _repo.getVentes();
}
