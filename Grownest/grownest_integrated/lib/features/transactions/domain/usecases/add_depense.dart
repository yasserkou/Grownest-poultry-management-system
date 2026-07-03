import '../repositories/finance_repository.dart';

class AddDepenseUseCase {
  final FinanceRepository _repo;
  const AddDepenseUseCase(this._repo);
  Future<void> call(double amount) => _repo.addLoss(amount);
}
