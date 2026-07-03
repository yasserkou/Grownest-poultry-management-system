import '../repositories/factures_repository.dart';

/// يُرجع المجموع المُعاد — Finance تم تحديثه في Repository
class ResetFactureUseCase {
  final FacturesRepository _repository;
  const ResetFactureUseCase(this._repository);

  Future<double> call(int index) => _repository.resetFacture(index);
}
