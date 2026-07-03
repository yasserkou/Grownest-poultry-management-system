import '../repositories/factures_repository.dart';

class AddFactureParams {
  final int    index;
  final double montant;
  const AddFactureParams({required this.index, required this.montant});
}

/// يُرجع المبلغ الفعلي المضاف (بعد Finance update في Repository)
/// Notifier يستخدمه لتحديث FinanceState فقط (لا Notifier coupling)
class AddFactureUseCase {
  final FacturesRepository _repository;
  const AddFactureUseCase(this._repository);

  Future<double> call(AddFactureParams p) =>
      _repository.addFacture(p.index, p.montant);
}
