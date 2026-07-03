// ============================================================
// FINANCE REPOSITORY — Abstract interface
// readSync() is synchronous — SharedPreferences pre-loaded in main()
// ============================================================

abstract class FinanceRepository {
  // Sync read — safe to call in Notifier.build()
  ({double revenue, double loss}) readSync();

  Future<void> addRevenue(double amount);
  Future<void> removeRevenue(double amount);
  Future<void> addLoss(double amount);
  Future<void> removeLoss(double amount);
  Future<void> resetForNewUser();
}
