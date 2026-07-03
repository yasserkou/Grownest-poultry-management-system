import '../repositories/factures_repository.dart';

/// يُرجع المبلغ المُلغى — Finance تم تحديثه في Repository
class UndoFactureUseCase {
  final FacturesRepository _repository;
  const UndoFactureUseCase(this._repository);

  Future<double> call(int index) => _repository.undoFacture(index);
}
