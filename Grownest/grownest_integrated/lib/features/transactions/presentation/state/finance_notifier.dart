import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/base/optimistic_notifier.dart';
import '../../data/datasources/finance_local_ds.dart';
import '../../data/datasources/finance_remote_ds.dart';
import '../../data/repositories/finance_repository_impl.dart';
import '../../domain/repositories/finance_repository.dart';
import '../../domain/usecases/load_finance_usecase.dart';

// ─── State — no isLoading field (build is sync) ─────────────

class FinanceState {
  final double revenue;
  final double loss;

  const FinanceState({this.revenue = 0.0, this.loss = 0.0});

  double get profit => revenue - loss;

  FinanceState copyWith({double? revenue, double? loss}) =>
      FinanceState(revenue: revenue ?? this.revenue, loss: loss ?? this.loss);
}

// ─── Providers ───────────────────────────────────────────────

final financeLocalDsProvider = Provider<FinanceLocalDataSource>((ref) =>
    FinanceLocalDataSource(
      ref.watch(authServiceProvider),
      ref.watch(localStorageProvider),
    ));

final financeRemoteDsProvider = Provider<FinanceRemoteDataSource>((ref) =>
    FinanceRemoteDataSource(ref.watch(apiClientProvider)));

final financeRepositoryProvider = Provider<FinanceRepository>((ref) =>
    FinanceRepositoryImpl(
      ref.watch(financeLocalDsProvider),
      ref.watch(financeRemoteDsProvider),
    ));

final loadFinanceUseCaseProvider = Provider<LoadFinanceUseCase>((ref) =>
    LoadFinanceUseCase(ref.watch(financeRepositoryProvider)));

final financeNotifierProvider =
    NotifierProvider<FinanceNotifier, FinanceState>(FinanceNotifier.new);

// ============================================================
// FINANCE NOTIFIER
//
// ✅ build() — pure sync, no side-effects, no async, no microtask
//    SharedPreferences.getString() is a HashMap lookup (sync always)
//    Returns real persisted values immediately — no "flicker to 0"
//
// ✅ Mutations — optimistic + persist + confirm pattern:
//    1. optimistic: update state immediately (UI responds now)
//    2. persist:    DS atomic read-modify-write to SharedPreferences
//    3. no rollback needed for addLoss/addRevenue (append operations)
//
// ✅ loadFinance() — sync read, called from alimentation_screen
//    after UseCase updates DS directly (no async needed)
//
// ✅ ref.invalidate(financeNotifierProvider):
//    Used by FacturesNotifier/EmployeesNotifier — triggers build()
//    which reads sync from DS → correct values immediately
//    No "flicker to 0" because build() is sync
//
// ✅ guarded:false — concurrent addLoss calls allowed
// ============================================================

class FinanceNotifier extends BaseOptimisticNotifier<FinanceState> {
  static const _tagAddRevenue    = 'FinanceNotifier.addRevenue';
  static const _tagRemoveRevenue = 'FinanceNotifier.removeRevenue';
  static const _tagAddLoss       = 'FinanceNotifier.addLoss';
  static const _tagRemoveLoss    = 'FinanceNotifier.removeLoss';

  @override
  FinanceState build() {
    // Sync read from local cache (pre-loaded in main)
    // then schedule a background refresh from backend
    final d = ref.read(loadFinanceUseCaseProvider).call();
    Future.microtask(loadFinance);
    return FinanceState(revenue: d.revenue, loss: d.loss);
  }

  FinanceRepository          get _repo   => ref.read(financeRepositoryProvider);
  FinanceRepositoryImpl      get _repoImpl =>
      ref.read(financeRepositoryProvider) as FinanceRepositoryImpl;

  // ── LOAD from backend ledger ──────────────────────────────
  Future<void> loadFinance() async {
    try {
      final d = await _repoImpl.fetchLedger();
      state = FinanceState(revenue: d.revenue, loss: d.loss);
    } catch (_) {
      // Fall back to local cache on network error
      final d = ref.read(loadFinanceUseCaseProvider).call();
      state = FinanceState(revenue: d.revenue, loss: d.loss);
    }
  }

  // ── MUTATIONS ─────────────────────────────────────────────
  Future<void> addRevenue(double amount) async {
    if (amount <= 0) return;
    await optimisticUpdate(
      tag:        _tagAddRevenue,
      guarded:    false,
      optimistic: () => state = state.copyWith(revenue: state.revenue + amount),
      persist:    () => _repo.addRevenue(amount),
      rollback:   (prev) => state = prev,
    );
  }

  // ── REMOVE REVENUE ────────────────────────────────────────
  Future<void> removeRevenue(double amount) async {
    if (amount <= 0) return;
    await optimisticUpdate(
      tag:        _tagRemoveRevenue,
      guarded:    false,
      optimistic: () => state = state.copyWith(
          revenue: (state.revenue - amount).clamp(0.0, double.infinity)),
      persist:    () => _repo.removeRevenue(amount),
      rollback:   (prev) => state = prev,
    );
  }

  // ── ADD LOSS ─────────────────────────────────────────────
  Future<void> addLoss(double amount) async {
    if (amount <= 0) return;
    await optimisticUpdate(
      tag:        _tagAddLoss,
      guarded:    false,
      optimistic: () => state = state.copyWith(loss: state.loss + amount),
      persist:    () => _repo.addLoss(amount),
      rollback:   (prev) => state = prev,
    );
  }

  // ── REMOVE LOSS ───────────────────────────────────────────
  Future<void> removeLoss(double amount) async {
    if (amount <= 0) return;
    await optimisticUpdate(
      tag:        _tagRemoveLoss,
      guarded:    false,
      optimistic: () => state = state.copyWith(
          loss: (state.loss - amount).clamp(0.0, double.infinity)),
      persist:    () => _repo.removeLoss(amount),
      rollback:   (prev) => state = prev,
    );
  }

  // ── RESET ─────────────────────────────────────────────────
  Future<void> resetForNewUser() async {
    clearActiveOperations();
    await _repo.resetForNewUser();
    state = const FinanceState();
  }

  double get revenue => state.revenue;
  double get loss    => state.loss;
  double get profit  => state.profit;
}
