import '../repositories/ventes_repository.dart';

class RemoveVenteUseCase {
  final VentesRepository _repo;
  const RemoveVenteUseCase(this._repo);

  Future<void> call(int index) => _repo.removeVente(index);
}
