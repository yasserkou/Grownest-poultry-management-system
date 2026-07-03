import '../repositories/finance_repository.dart';

// ============================================================
// LOAD FINANCE USE CASE
// ✅ SYNCHRONOUS — SharedPreferences pre-loaded in main()
// Safe to call directly in Notifier.build() with no side-effects
// ============================================================

class LoadFinanceUseCase {
  final FinanceRepository _repo;
  const LoadFinanceUseCase(this._repo);

  // sync — no Future, no await
  ({double revenue, double loss}) call() => _repo.readSync();
}
