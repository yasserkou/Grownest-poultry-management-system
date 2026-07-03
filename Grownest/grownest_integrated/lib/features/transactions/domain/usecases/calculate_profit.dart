import '../repositories/finance_repository.dart';

class CalculateProfitUseCase {
  final FinanceRepository _repo;
  const CalculateProfitUseCase(this._repo);

  double call({double prixDepenses = 0, double manualDepenses = 0}) {
    return _repo.revenue - _repo.loss - prixDepenses - manualDepenses;
  }
}

