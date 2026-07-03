import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/base/optimistic_notifier.dart';
import '../../data/datasources/factures_local_ds.dart';
import '../../data/datasources/factures_remote_ds.dart';
import '../../data/repositories/factures_repository_impl.dart';
import '../../domain/entities/factures.dart';
import '../../domain/repositories/factures_repository.dart';
import '../../domain/usecases/add_facture_usecase.dart';
import '../../domain/usecases/init_factures_usecase.dart';
import '../../domain/usecases/reset_facture_usecase.dart';
import '../../domain/usecases/undo_facture_usecase.dart';
import 'finance_notifier.dart';

// ── Typed State ───────────────────────────────────────────────
class FacturesState {
  final List<FactureEntity> factures;
  final bool isLoading;
  const FacturesState({this.factures = const [], this.isLoading = false});
  const FacturesState.initial() : factures = const [], isLoading = false;
  FacturesState copyWith({List<FactureEntity>? factures, bool? isLoading}) =>
      FacturesState(
        factures:  factures  ?? this.factures,
        isLoading: isLoading ?? this.isLoading,
      );
}

// ============================================================
// INFRASTRUCTURE PROVIDERS
// ============================================================

final facturesLocalDsProvider = Provider<FacturesLocalDataSource>((ref) =>
    FacturesLocalDataSource(
      ref.watch(authServiceProvider),
      ref.watch(localStorageProvider),
    ));

final facturesRemoteDsProvider = Provider<FacturesRemoteDataSource>((ref) =>
    FacturesRemoteDataSource(ref.watch(apiClientProvider)));

final facturesRepositoryProvider = Provider<FacturesRepository>((ref) =>
    FacturesRepositoryImpl(
      ref.watch(facturesLocalDsProvider),
      ref.watch(facturesRemoteDsProvider),
    ));

final initFacturesUseCaseProvider = Provider<InitFacturesUseCase>((ref) =>
    InitFacturesUseCase(ref.watch(facturesRepositoryProvider)));

final addFactureUseCaseProvider = Provider<AddFactureUseCase>((ref) =>
    AddFactureUseCase(ref.watch(facturesRepositoryProvider)));

final undoFactureUseCaseProvider = Provider<UndoFactureUseCase>((ref) =>
    UndoFactureUseCase(ref.watch(facturesRepositoryProvider)));

final resetFactureUseCaseProvider = Provider<ResetFactureUseCase>((ref) =>
    ResetFactureUseCase(ref.watch(facturesRepositoryProvider)));

final facturesNotifierProvider =
    NotifierProvider<FacturesNotifier, FacturesState>(FacturesNotifier.new);

// ============================================================
// FACTURES NOTIFIER — BaseOptimisticNotifier
//
// Finance Flow الكامل:
//   FacturesNotifier.addFacture()
//     → AddFactureUseCase
//       → FacturesRepository.addFacture()
//         → FacturesLocalDataSource (يحفظ + يُرجع amount)
//         → FinanceRepository.addLoss(amount)
//           → FinanceLocalDataSource (يحفظ)
//
// بعد نجاح persist:
//   ref.invalidate(financeNotifierProvider)
//   → FinanceNotifier يُعيد بناء نفسه تلقائياً من DS
//   → لا استدعاء مباشر لـ FinanceNotifier
//
// ✅ Notifier → UseCase فقط
// ✅ ref.invalidate خارج persist() — Riverpod state refresh
// ✅ لا Business Logic في Notifier
// ============================================================

class FacturesNotifier extends BaseOptimisticNotifier<FacturesState> {
  @override
  FacturesState build() => const FacturesState.initial();

  static const _tagInit  = 'FacturesNotifier.init';
  static const _tagAdd   = 'FacturesNotifier.add';
  static const _tagUndo  = 'FacturesNotifier.undo';
  static const _tagReset = 'FacturesNotifier.reset';

  Future<void> init() async {
    if (state.isLoading) return;
    // ✅ Always reload — no stale guard on data presence
    state = state.copyWith(isLoading: true);
    List<Map<String, dynamic>> raw = [];
    await safeLoad(
      tag:    _tagInit,
      load:   () async { raw = await ref.read(initFacturesUseCaseProvider).call(); },
      onDone: () => state = FacturesState(
          factures: raw.map(FactureEntity.fromMap).toList()),
      onFail: (_) => state = const FacturesState.initial(),
    );
  }

  Future<void> addFacture(int index, double montant) async {
    if (index < 0 || index >= state.factures.length) return;
    final original = state.factures[index];
    final newRecord = FactureRecord(
        date: DateTime.now().toIso8601String(), montant: montant);
    final newStack = [...original.historyStack, original.history];
    final updated  = original.copyWith(
        history: [...original.history, newRecord],
        historyStack: newStack);
    final newList  = [...state.factures];
    newList[index] = updated;

    final result = await optimisticUpdate(
      tag:        _tagAdd,
      guarded:    false,
      optimistic: () => state = FacturesState(factures: newList),
      persist:    () => ref
          .read(addFactureUseCaseProvider)
          .call(AddFactureParams(index: index, montant: montant)),
      rollback:   (prev) => state = prev,
    );
    if (result is OptimisticSuccess) {
      ref.invalidate(financeNotifierProvider);
    }
  }

  Future<void> undoFacture(int index) async {
    if (index < 0 || index >= state.factures.length) return;
    final original = state.factures[index];
    if (original.historyStack.isEmpty) return;
    final prevHistory = original.historyStack.last;
    final newStack    = original.historyStack.sublist(
        0, original.historyStack.length - 1);
    final updated  = original.copyWith(
        history: prevHistory, historyStack: newStack);
    final newList  = [...state.factures];
    newList[index] = updated;

    final result = await optimisticUpdate(
      tag:        _tagUndo,
      guarded:    false,
      optimistic: () => state = FacturesState(factures: newList),
      persist:    () => ref.read(undoFactureUseCaseProvider).call(index),
      rollback:   (prev) => state = prev,
    );
    if (result is OptimisticSuccess) {
      ref.invalidate(financeNotifierProvider);
    }
  }

  Future<void> resetFacture(int index) async {
    if (index < 0 || index >= state.factures.length) return;
    final newList  = [...state.factures];
    newList[index] = state.factures[index].copyWith(
        history: [], historyStack: []);

    final result = await optimisticUpdate(
      tag:        _tagReset,
      guarded:    false,
      optimistic: () => state = FacturesState(factures: newList),
      persist:    () => ref.read(resetFactureUseCaseProvider).call(index),
      rollback:   (prev) => state = prev,
    );
    if (result is OptimisticSuccess) {
      ref.invalidate(financeNotifierProvider);
    }
  }
}
