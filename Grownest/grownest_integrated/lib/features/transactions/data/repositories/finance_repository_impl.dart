import 'package:flutter/foundation.dart';
import '../../domain/repositories/finance_repository.dart';
import '../datasources/finance_local_ds.dart';
import '../datasources/finance_remote_ds.dart';

/// ─────────────────────────────────────────────────────────────
/// FinanceRepositoryImpl — Remote-first ledger
/// ─────────────────────────────────────────────────────────────
/// Backend /api/finance/ledger/ is the source of truth for
/// revenue/loss/profit.  Local cache is only a fast read-sync
/// fallback (used by readSync() called from the UI without await).
/// ─────────────────────────────────────────────────────────────
class FinanceRepositoryImpl implements FinanceRepository {
  final FinanceLocalDataSource  _local;
  final FinanceRemoteDataSource _remote;

  const FinanceRepositoryImpl(this._local, this._remote);

  /// Synchronous read from local cache — used by UI text fields
  @override
  ({double revenue, double loss}) readSync() => _local.readSync();

  /// Pull ledger from backend and refresh local cache.
  /// Called by FinanceNotifier.loadFinance().
  Future<({double revenue, double loss, double profit})> fetchLedger() async {
    final data    = await _remote.getLedger();
    final revenue = _toDouble(data['revenue']);
    final loss    = _toDouble(data['loss']);
    final profit  = _toDouble(data['profit']);
    // Refresh local cache so readSync() stays current
    await _local.setValues(revenue: revenue, loss: loss);
    return (revenue: revenue, loss: loss, profit: profit);
  }

  // ── Write helpers (local only — backend adjusts via POST on specific operations) ──
  // These are called from EmployeesRepositoryImpl / FacturesRepositoryImpl only
  // when we know the backend has already persisted the change (e.g. via addSalary/addEntry)
  // and we want to keep the local readSync() cache consistent.
  @override
  Future<void> addRevenue(double a)    async => _local.addRevenue(a);
  @override
  Future<void> removeRevenue(double a) async => _local.removeRevenue(a);
  @override
  Future<void> addLoss(double a)       async => _local.addLoss(a);
  @override
  Future<void> removeLoss(double a)    async => _local.removeLoss(a);
  @override
  Future<void> resetForNewUser()       async => _local.resetForNewUser();

  double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num)  return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }
}
