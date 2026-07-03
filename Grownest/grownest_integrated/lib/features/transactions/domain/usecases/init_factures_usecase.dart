import '../repositories/factures_repository.dart';

class InitFacturesUseCase {
  final FacturesRepository _repo;
  const InitFacturesUseCase(this._repo);

  Future<List<Map<String, dynamic>>> call() => _repo.getFactures();
}
