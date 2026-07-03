import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/base/optimistic_notifier.dart';
import '../../data/datasources/alerts_local_ds.dart';
import '../../data/datasources/alerts_remote_ds.dart';
import '../../data/repositories/alerts_repository_impl.dart';
import '../../domain/entities/alert.dart';
import '../../domain/repositories/alerts_repository.dart';
import '../../domain/usecases/add_alimentation_alert_usecase.dart';
import '../../domain/usecases/add_mortality_alert_usecase.dart';
import '../../domain/usecases/add_vaccin_alert_usecase.dart';
import '../../domain/usecases/get_alerts.dart';
import '../../domain/usecases/remove_alert_usecase.dart';
import '../../domain/usecases/reset_alerts_usecase.dart';

final alertsLocalDsProvider = Provider<AlertsLocalDataSource>((ref) =>
    AlertsLocalDataSource(
      ref.watch(authServiceProvider),
      ref.watch(localStorageProvider),
    ));

final alertsRemoteDsProvider = Provider<AlertsRemoteDataSource>((ref) =>
    AlertsRemoteDataSource(ref.watch(apiClientProvider)));

final alertsRepositoryProvider = Provider<AlertsRepository>((ref) =>
    AlertsRepositoryImpl(
      ref.watch(alertsLocalDsProvider),
      ref.watch(alertsRemoteDsProvider),
    ));

final getAlertsUseCaseProvider = Provider<GetAlertsUseCase>((ref) =>
    GetAlertsUseCase(ref.watch(alertsRepositoryProvider)));

final addAlimentationAlertUseCaseProvider =
    Provider<AddAlimentationAlertUseCase>((ref) =>
        AddAlimentationAlertUseCase(ref.watch(alertsRepositoryProvider)));

final addMortalityAlertUseCaseProvider =
    Provider<AddMortalityAlertUseCase>((ref) =>
        AddMortalityAlertUseCase(ref.watch(alertsRepositoryProvider)));

final addVaccinAlertUseCaseProvider =
    Provider<AddVaccinAlertUseCase>((ref) =>
        AddVaccinAlertUseCase(ref.watch(alertsRepositoryProvider)));

final removeAlertUseCaseProvider = Provider<RemoveAlertUseCase>((ref) =>
    RemoveAlertUseCase(ref.watch(alertsRepositoryProvider)));

final resetAlertsUseCaseProvider = Provider<ResetAlertsUseCase>((ref) =>
    ResetAlertsUseCase(ref.watch(alertsRepositoryProvider)));

final alertsNotifierProvider =
    NotifierProvider<AlertsNotifier, AsyncUiState<List<AlertEntity>>>(
        AlertsNotifier.new);

class AlertsNotifier
    extends BaseOptimisticNotifier<AsyncUiState<List<AlertEntity>>> {

  @override
  AsyncUiState<List<AlertEntity>> build() => const AsyncUiState.initial();

  static const _tagInit            = 'AlertsNotifier.init';
  static const _tagAddAlimentation = 'AlertsNotifier.addAlimentationAlert';
  static const _tagAddMortality    = 'AlertsNotifier.addMortalityAlert';
  static const _tagAddVaccin       = 'AlertsNotifier.addVaccinAlert';
  static const _tagRemove          = 'AlertsNotifier.removeAt';

  AsyncUiState<List<AlertEntity>> _loaded(List<AlertEntity> list) =>
      AsyncUiState(data: list, isLoading: false);

  // ── INIT ─────────────────────────────────────────────────
  Future<void> init() async {
    if (state.isLoading) return;
    state = const AsyncUiState.loading();
    List<AlertEntity> result = [];
    await safeLoad(
      tag:    _tagInit,
      load:   () async {
        result = await ref.read(getAlertsUseCaseProvider).call();
      },
      onDone: () => state = _loaded(result),
      onFail: (_) => state = _loaded([]),
    );
  }

  // ── ADD ALIMENTATION ─────────────────────────────────────
  Future<void> addAlimentationAlert({
    required String lot,
    required String food,
    required double quantity,
    required String date,
  }) async {
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempAlert = AlertEntity(
      id:       tempId,
      type:     'alimentation',
      lot:      lot.isNotEmpty  ? lot  : 'Inconnu',
      food:     food.isNotEmpty ? food : 'Non défini',
      quantity: quantity,
      reason:   quantity <= 0 ? 'Stock terminé' : 'Stock faible',
      date:     date.isNotEmpty ? date : DateTime.now().toIso8601String(),
    );
    AlertEntity? realAlert;

    final result = await optimisticUpdate(
      tag:        _tagAddAlimentation,
      guarded:    false,
      optimistic: () => state = _loaded([tempAlert, ...(state.data ?? [])]),
      persist:    () async {
        realAlert = await ref
            .read(addAlimentationAlertUseCaseProvider)
            .call(AddAlimentationAlertParams(
                lot: lot, food: food, quantity: quantity, date: date));
      },
      rollback: (prev) => state = prev,
    );
    if (result is OptimisticSuccess && realAlert != null) {
      _replaceTemp(tempId, realAlert!);
    }
  }

  // ── ADD MORTALITY ─────────────────────────────────────────
  Future<void> addMortalityAlert({
    required String lot,
    required String reason,
    required int    number,
    required String date,
  }) async {
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempAlert = AlertEntity(
      id:     tempId,
      type:   'mortality',
      lot:    lot.isNotEmpty    ? lot    : 'Inconnu',
      reason: reason.isNotEmpty ? reason : 'Cause inconnue',
      number: number,
      date:   date.isNotEmpty   ? date   : DateTime.now().toIso8601String(),
    );
    AlertEntity? realAlert;

    final result = await optimisticUpdate(
      tag:        _tagAddMortality,
      guarded:    false,
      optimistic: () => state = _loaded([tempAlert, ...(state.data ?? [])]),
      persist:    () async {
        realAlert = await ref
            .read(addMortalityAlertUseCaseProvider)
            .call(AddMortalityAlertParams(
                lot: lot, reason: reason, number: number, date: date));
      },
      rollback: (prev) => state = prev,
    );
    if (result is OptimisticSuccess && realAlert != null) {
      _replaceTemp(tempId, realAlert!);
    }
  }

  // ── ADD VACCIN ────────────────────────────────────────────
  /// يُستدعى من VaccinsScreen عند الضغط على "Fait"
  Future<void> addVaccinAlert({
    required String lot,
    required String vaccinName,
    required int    scheduledDay,
    required String date,
  }) async {
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempAlert = AlertEntity(
      id:           tempId,
      type:         'vaccin',
      lot:          lot.isNotEmpty ? lot : 'Inconnu',
      vaccinName:   vaccinName,
      scheduledDay: scheduledDay,
      reason:       'Vaccin effectué: $vaccinName (Jour $scheduledDay)',
      date:         date.isNotEmpty ? date : DateTime.now().toIso8601String(),
    );
    AlertEntity? realAlert;

    final result = await optimisticUpdate(
      tag:        _tagAddVaccin,
      guarded:    false,
      optimistic: () => state = _loaded([tempAlert, ...(state.data ?? [])]),
      persist:    () async {
        realAlert = await ref
            .read(addVaccinAlertUseCaseProvider)
            .call(AddVaccinAlertParams(
                lot:          lot,
                vaccinName:   vaccinName,
                scheduledDay: scheduledDay,
                date:         date));
      },
      rollback: (prev) => state = prev,
    );
    if (result is OptimisticSuccess && realAlert != null) {
      _replaceTemp(tempId, realAlert!);
    }
  }

  // ── REMOVE ────────────────────────────────────────────────
  Future<void> removeAt(int index) async {
    final current = state.data ?? [];
    if (index < 0 || index >= current.length) return;
    await optimisticUpdate(
      tag:        _tagRemove,
      guarded:    true,
      optimistic: () => state = _loaded([...current]..removeAt(index)),
      persist:    () => ref.read(removeAlertUseCaseProvider).call(
          RemoveAlertParams(index)),
      rollback:   (prev) => state = prev,
    );
  }

  void resetForNewUser() {
    clearActiveOperations();
    ref.read(resetAlertsUseCaseProvider).call();
    state = const AsyncUiState.initial();
  }

  List<AlertEntity> get alerts => state.data ?? [];

  void _replaceTemp(String tempId, AlertEntity real) {
    final current = state.data ?? [];
    final idx = current.indexWhere((a) => a.id == tempId);
    if (idx >= 0) {
      final newList = [...current];
      newList[idx]  = real;
      state = _loaded(newList);
    }
  }
}
