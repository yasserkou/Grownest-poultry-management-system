import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/base/optimistic_notifier.dart';
import '../../../alerts/domain/usecases/add_alimentation_alert_usecase.dart';
import '../../../alerts/presentation/state/alerts_notifier.dart';
import '../../../poulets/presentation/state/poulet_notifier.dart';
import '../../data/datasources/alimentation_local_ds.dart';
import '../../data/datasources/alimentation_remote_ds.dart';
import '../../domain/usecases/add_food_expense_usecase.dart';
import '../../domain/usecases/add_more_food_usecase.dart';
import '../../domain/usecases/record_consumption_usecase.dart';

// ─── State ────────────────────────────────────────────────────

class AlimentationState {
  const AlimentationState();
}

// ─── Providers ───────────────────────────────────────────────

final alimentationLocalDsProvider =
    Provider<AlimentationLocalDataSource>((_) => AlimentationLocalDataSource());

final alimentationRemoteDsProvider =
    Provider<AlimentationRemoteDataSource>((ref) =>
        AlimentationRemoteDataSource(ref.watch(apiClientProvider)));

final addFoodExpenseUseCaseProvider = Provider<AddFoodExpenseUseCase>((ref) =>
    AddFoodExpenseUseCase(
      ref.watch(pouletRepositoryProvider),
      ref.watch(alimentationRemoteDsProvider),
      ref.watch(alimentationLocalDsProvider),
    ));

final addMoreFoodUseCaseProvider = Provider<AddMoreFoodUseCase>((ref) =>
    AddMoreFoodUseCase(
      ref.watch(pouletRepositoryProvider),
      ref.watch(alimentationRemoteDsProvider),
      ref.watch(alimentationLocalDsProvider),
    ));

final recordConsumptionUseCaseProvider =
    Provider<RecordConsumptionUseCase>((ref) => RecordConsumptionUseCase(
          ref.watch(pouletRepositoryProvider),
          ref.watch(alimentationRemoteDsProvider),
          ref.watch(alimentationLocalDsProvider),
        ));

final alimentationNotifierProvider =
    NotifierProvider<AlimentationNotifier, AlimentationState>(
        AlimentationNotifier.new);

// ============================================================
// ALIMENTATION NOTIFIER
//
// Architecture:
// Notifier → UseCase → (PouletRepository + FinanceRepository)
//
// Returns updatedLot so the SCREEN can sync PouletNotifier state.
// Finance UI sync: Screen calls financeNotifier.loadFinance() after persist.
// This is correct: Screen is the coordinator between Notifiers.
// ✅ No Notifier → Notifier inside this class
// ✅ No versionProvider, no keepAlive, no invalidate
// ============================================================

class AlimentationNotifier extends BaseOptimisticNotifier<AlimentationState> {
  @override
  AlimentationState build() => const AlimentationState();

  static const _tagAdd         = 'AlimentationNotifier.addFood';
  static const _tagConsumption = 'AlimentationNotifier.recordConsumption';
  static const _tagAddMore     = 'AlimentationNotifier.addMoreFood';

  AlimentationLocalDataSource get _calc =>
      ref.read(alimentationLocalDsProvider);

  // ── ADD FOOD — returns updatedLot for Screen to update PouletNotifier ──
  Future<Map<String, dynamic>?> addFoodToLot({
    required Map<String, dynamic> lot,
    required String               foodType,
    required double               quantity,
    required double               price,
  }) async {
    if (foodType.isEmpty || quantity <= 0) return null;
    Map<String, dynamic>? result;

    await safePersist(
      tag: _tagAdd,
      persist: () async {
        // UseCase: POST /api/tracking/feed/ + updates PouletRepo local cache
        // Backend automatically creates a Finance Depense for the feed purchase
        result = await ref.read(addFoodExpenseUseCaseProvider).call(
          lot: lot, foodType: foodType, quantity: quantity, price: price,
        );
      },
    );
    return result;
  }

  // ── RECORD CONSUMPTION — returns updatedLot ───────────────────
  Future<Map<String, dynamic>?> recordConsumption({
    required Map<String, dynamic> lot,
    required String               foodType,
    required double               consumed,
  }) async {
    if (consumed <= 0) return null;
    final originalQty = _getQty(lot, foodType);
    Map<String, dynamic>? result;

    await safePersist(
      tag: _tagConsumption,
      persist: () async {
        final r = await ref.read(recordConsumptionUseCaseProvider).call(
          lot: lot, foodType: foodType, consumed: consumed,
        );
        result = r.updatedLot;
        // Backend already creates alert when stock < 20%; also create locally
        if (r.newQty > 0 && r.newQty <= originalQty * 0.2) {
          await ref.read(addAlimentationAlertUseCaseProvider).call(
            AddAlimentationAlertParams(
              lot:      lot['nom'],
              food:     foodType,
              quantity: r.newQty,
              date:     DateTime.now().toIso8601String().substring(0, 10),
            ),
          );
          ref.invalidate(alertsNotifierProvider);
        }
      },
    );
    return result;
  }

  // ── ADD MORE FOOD — returns updatedLot ───────────────────────
  Future<Map<String, dynamic>?> addMoreFood({
    required Map<String, dynamic> lot,
    required String               foodType,
    required double               added,
    required double               price,
  }) async {
    if (added <= 0) return null;
    Map<String, dynamic>? result;

    await safePersist(
      tag: _tagAddMore,
      persist: () async {
        // POST /api/tracking/feed/ again for more stock
        result = await ref.read(addMoreFoodUseCaseProvider).call(
          lot: lot, foodType: foodType, added: added, price: price,
        );
      },
    );
    return result;
  }

  double _getQty(Map<String, dynamic> lot, String foodType) {
    final foods = lot['foods'] as List? ?? [];
    final food  = foods.firstWhere(
        (f) => f['type'] == foodType, orElse: () => <String, dynamic>{});
    return (food['quantity'] as num?)?.toDouble() ?? 0;
  }
}
