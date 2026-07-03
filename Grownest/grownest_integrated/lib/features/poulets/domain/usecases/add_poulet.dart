import '../repositories/poulet_repository.dart';

class AddPouletUseCase {
  final PouletRepository _repository;
  const AddPouletUseCase(this._repository);

  Future<Map<String, dynamic>> call(Map<String, dynamic> lot) => _repository.addLot(lot);
}
