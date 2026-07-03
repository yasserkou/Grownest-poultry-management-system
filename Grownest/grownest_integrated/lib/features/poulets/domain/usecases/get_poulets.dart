import '../repositories/poulet_repository.dart';

class GetPouletsUseCase {
  final PouletRepository _repository;
  const GetPouletsUseCase(this._repository);

  Future<List<Map<String, dynamic>>> call() => _repository.getLots();
}
