import 'dart:async';
import 'dart:convert';
import '../../../../core/constants/storage_keys.dart';
import '../../../../shared/services/auth_service.dart';
import '../../../../shared/services/local_storage_service.dart';

// ============================================================
// FINANCE LOCAL DATA SOURCE — Stateless + Atomic writes
//
// Race condition fix: _lock serialises all write operations.
// Multiple concurrent addLoss/addRevenue calls are queued —
// each reads the latest value after the previous write completes.
// SharedPreferences.setString is async; without serialisation,
// two concurrent calls can both read the same value and one
// update is lost (lost-update anomaly).
// ============================================================

class FinanceLocalDataSource {
  final AuthService         _auth;
  final LocalStorageService _storage;

  FinanceLocalDataSource(this._auth, this._storage);

  // ── Mutex: serialises all write operations ───────────────
  Future<void>? _pending;

  String? get _uid => _auth.getCurrentUserId();
  String  _key(String uid) => StorageKeys.finance(uid);

  // ── SYNC READ — SharedPreferences pre-loaded in main() ───
  ({double revenue, double loss}) readSync() {
    final uid = _uid;
    if (uid == null) return (revenue: 0.0, loss: 0.0);
    final raw = _storage.getString(_key(uid));
    if (raw == null || raw.isEmpty) return (revenue: 0.0, loss: 0.0);
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      return (
        revenue: (m['revenue'] as num?)?.toDouble() ?? 0.0,
        loss:    (m['loss']    as num?)?.toDouble() ?? 0.0,
      );
    } catch (_) {
      return (revenue: 0.0, loss: 0.0);
    }
  }

  // ── ATOMIC WRITE — serialised via _lock ──────────────────
  Future<void> _atomicUpdate(
    double Function(double revenue, double loss) updater_revenue,
    double Function(double revenue, double loss) updater_loss,
  ) async {
    // Chain onto the pending future so writes are sequential
    final previous = _pending;
    final completer = Completer<void>();
    _pending = completer.future;

    try {
      if (previous != null) await previous.catchError((_) {});
      final c = readSync();
      final newRevenue = updater_revenue(c.revenue, c.loss);
      final newLoss    = updater_loss(c.revenue, c.loss);
      final uid = _uid;
      if (uid != null) {
        await _storage.setString(
          _key(uid),
          jsonEncode({'revenue': newRevenue, 'loss': newLoss}),
        );
      }
      completer.complete();
    } catch (e) {
      completer.completeError(e);
      rethrow;
    }
  }

  // ── ADD / REMOVE — all serialised ────────────────────────
  Future<void> addRevenue(double amount) => _atomicUpdate(
    (r, l) => r + amount,
    (r, l) => l,
  );

  Future<void> removeRevenue(double amount) => _atomicUpdate(
    (r, l) => (r - amount).clamp(0.0, double.infinity),
    (r, l) => l,
  );

  Future<void> addLoss(double amount) => _atomicUpdate(
    (r, l) => r,
    (r, l) => l + amount,
  );

  Future<void> removeLoss(double amount) => _atomicUpdate(
    (r, l) => r,
    (r, l) => (l - amount).clamp(0.0, double.infinity),
  );

  Future<void> resetForNewUser() async {
    _pending = null; // cancel any pending chain for old user
    final uid = _uid;
    if (uid != null) {
      await _storage.setString(
        _key(uid),
        jsonEncode({'revenue': 0.0, 'loss': 0.0}),
      );
    }
  }

  /// Sync local cache from backend ledger values
  Future<void> setValues({required double revenue, required double loss}) =>
      _atomicUpdate(
        (r, l) => revenue,
        (r, l) => loss,
      );
}
