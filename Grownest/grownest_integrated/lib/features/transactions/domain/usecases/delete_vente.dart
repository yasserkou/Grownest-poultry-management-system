import '../repositories/ventes_repository.dart';
class DeleteVenteUseCase {
  final VentesRepository _repo;
  const DeleteVenteUseCase(this._repo);
  Future<void> call(int index) => _repo.removeVente(index);
}
