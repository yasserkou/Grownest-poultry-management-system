import '../repositories/ventes_repository.dart';

class AddVenteUseCase {
  final VentesRepository _repo;
  const AddVenteUseCase(this._repo);

  Future<void> call(Map<String, dynamic> vente) => _repo.addVente(vente);
}
