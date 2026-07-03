import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/base/optimistic_notifier.dart';
import '../../../poulets/domain/repositories/poulet_repository.dart';
import '../../../poulets/presentation/state/poulet_notifier.dart';
import '../../../poulets/presentation/state/poulet_state.dart';
import '../../data/datasources/vaccins_local_ds.dart';
import '../../data/datasources/vaccins_remote_ds.dart';
import '../../data/repositories/vaccins_repository_impl.dart';
import '../../domain/entities/vaccin_entity.dart';
import '../../domain/repositories/vaccins_repository.dart';
import '../../domain/usecases/generate_vaccins_usecase.dart';
import '../../domain/usecases/get_vaccins_usecase.dart';
import '../../domain/usecases/mark_vaccin_done_usecase.dart';
import '../../domain/usecases/delete_vaccins_usecase.dart';

class VaccinsState {
  final List<VaccinEntity> vaccins;
  final Set<String>        selectedIds;
  final bool               selectionMode;
  final bool               isLoading;

  const VaccinsState({
    this.vaccins       = const [],
    this.selectedIds   = const {},
    this.selectionMode = false,
    this.isLoading     = false,
  });

  int get pendingCount => vaccins.where((v) => v.isPending).length;

  VaccinsState copyWith({
    List<VaccinEntity>? vaccins,
    Set<String>?        selectedIds,
    bool?               selectionMode,
    bool?               isLoading,
  }) => VaccinsState(
    vaccins:       vaccins       ?? this.vaccins,
    selectedIds:   selectedIds   ?? this.selectedIds,
    selectionMode: selectionMode ?? this.selectionMode,
    isLoading:     isLoading     ?? this.isLoading,
  );
}

final vaccinsLocalDsProvider = Provider<VaccinsLocalDataSource>((ref) =>
    VaccinsLocalDataSource(ref.watch(pouletLocalDsProvider)));

final vaccinsRemoteDsProvider = Provider<VaccinsRemoteDataSource>((ref) =>
    VaccinsRemoteDataSource(ref.watch(apiClientProvider)));

final vaccinsRepositoryProvider = Provider<VaccinsRepository>((ref) =>
    VaccinsRepositoryImpl(
      ref.watch(vaccinsLocalDsProvider),
      ref.watch(vaccinsRemoteDsProvider),
      ref.watch(pouletLocalDsProvider),
    ));

final generateVaccinsUseCaseProvider =
    Provider<GenerateVaccinsUseCase>((_) => const GenerateVaccinsUseCase());

final getVaccinsUseCaseProvider = Provider<GetVaccinsUseCase>((ref) =>
    GetVaccinsUseCase(ref.watch(vaccinsRepositoryProvider)));

final markVaccinDoneUseCaseProvider = Provider<MarkVaccinDoneUseCase>((ref) =>
    MarkVaccinDoneUseCase(ref.watch(vaccinsRepositoryProvider)));

final deleteVaccinsUseCaseProvider = Provider<DeleteVaccinsUseCase>((ref) =>
    DeleteVaccinsUseCase(ref.watch(vaccinsRepositoryProvider)));

final vaccinsNotifierProvider =
    NotifierProvider<VaccinsNotifier, VaccinsState>(VaccinsNotifier.new);

// ============================================================
// VACCINS NOTIFIER
//
// ✅ build() — pure: watches pouletNotifierProvider + sets up timer ONCE
//    Timer is created with ref.onDispose — exactly one active per lifecycle
//    No Timer(Duration.zero) in build — uses ref.listen instead
//
// ✅ ref.listen: when lots change, schedules _recompute() after frame
//    Uses addPostFrameCallback to avoid setState-during-build
//
// ✅ Timer.periodic(1 min): time reactivity — new vaccins appear automatically
//    Cancelled on dispose — no memory leak
//
// ✅ _recompute(): reads fresh lots from pouletRepository (DS, not UI state)
//    await _getUC.call() — ensures PouletLocalDS.loadLots() first
//    DateTime.now() — always current
//    safeLoad tag — deduplicates concurrent calls
//
// ✅ No ref.invalidate, no forceReload, no version counters
// ✅ No Notifier → Notifier coupling
// ============================================================

class VaccinsNotifier extends BaseOptimisticNotifier<VaccinsState> {
  static const _tagLoad     = 'VaccinsNotifier.load';
  static const _tagMarkDone = 'VaccinsNotifier.markDone';
  static const _tagDelete   = 'VaccinsNotifier.deleteSelected';

  @override
  VaccinsState build() {
    // ✅ Single periodic timer — created once, cancelled on dispose
    final timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!state.isLoading) _recompute();
    });
    ref.onDispose(timer.cancel);

    // ✅ ref.listen: reactive to lot changes — no Timer in build body
    // addPostFrameCallback: defers out of build frame, no setState-during-build
    ref.listen<PouletState>(pouletNotifierProvider, (prev, next) {
      if (!next.isLoaded) return;
      // ✅ FIXED: use typed .entities — no stale .lots getter
      // Fingerprint by entity.id + entity.jour to detect real changes
      final prevFp = (prev?.entities ?? [])
          .map((e) => '${e.id}_${e.jour}').toList()..sort();
      final nextFp = next.entities
          .map((e) => '${e.id}_${e.jour}').toList()..sort();
      final unchanged = prevFp.length == nextFp.length &&
          List.generate(prevFp.length, (i) => prevFp[i] == nextFp[i])
              .every((v) => v);
      if (unchanged && prev?.isLoaded == true) return;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!state.isLoading) _recompute();
      });
    });

    return const VaccinsState();
  }

  GenerateVaccinsUseCase get _generate => ref.read(generateVaccinsUseCaseProvider);
  GetVaccinsUseCase      get _getUC    => ref.read(getVaccinsUseCaseProvider);
  MarkVaccinDoneUseCase  get _markDone => ref.read(markVaccinDoneUseCaseProvider);
  DeleteVaccinsUseCase   get _delete   => ref.read(deleteVaccinsUseCaseProvider);

  Future<void> _recompute() async {
    List<VaccinEntity> generated = [];
    await safeLoad(
      tag:  _tagLoad,
      load: () async {
        final lots     = await ref.read(pouletRepositoryProvider).getLots();
        final existing = await _getUC.call();
        generated = _generate.call(lots: lots, existingVaccins: existing);
        final newOnes  = _generate.newVaccinsOnly(lots: lots, existingVaccins: existing);
        if (newOnes.isNotEmpty) {
          final merged = List<VaccinEntity>.from(existing)..addAll(newOnes);
          await ref.read(vaccinsRepositoryProvider).saveVaccins(merged);
        }
      },
      onDone: () => state = state.copyWith(
        vaccins: generated, selectedIds: {}, selectionMode: false, isLoading: false,
      ),
      onFail: (_) => state = state.copyWith(isLoading: false),
    );
  }

  Future<void> load() => _recompute();

  Future<void> markDone(String vaccinId) async {
    final all = await _getUC.call();
    final target = all.firstWhere(
      (v) => v.id == vaccinId,
      orElse: () => VaccinEntity(id: vaccinId, lotId: '', name: '', scheduledDay: 0),
    );
    final doneDate = DateTime.now().toIso8601String();
    final updated  = target.copyWith(isDone: true, dateDone: doneDate);

    await optimisticUpdate(
      tag:        _tagMarkDone,
      guarded:    false,
      optimistic: () {
        state = state.copyWith(
          vaccins: state.vaccins
              .map((v) => v.id != vaccinId
                  ? v
                  : v.copyWith(isDone: true, dateDone: doneDate))
              .toList(),
        );
      },
      persist: () async {
        // 1) backend
        final repo = ref.read(vaccinsRepositoryProvider) as VaccinsRepositoryImpl;
        await repo.markDoneRemote(updated);
        // 2) local
        await _markDone.call(
            MarkVaccinDoneParams(vaccins: all, vaccinId: vaccinId));
      },
      rollback: (prev) => state = prev,
    );
  }

  Future<void> deleteSelected() async {
    final ids = Set<String>.from(state.selectedIds);
    if (ids.isEmpty) return;
    final all  = await _getUC.call();
    final repo = ref.read(vaccinsRepositoryProvider) as VaccinsRepositoryImpl;

    await optimisticUpdate(
      tag:        _tagDelete,
      guarded:    false,
      optimistic: () {
        state = state.copyWith(
          vaccins:       state.vaccins.where((v) => !ids.contains(v.id)).toList(),
          selectedIds:   {},
          selectionMode: false,
        );
      },
      persist: () async {
        // backend (soft-delete)
        for (final v in all.where((v) => ids.contains(v.id))) {
          await repo.deleteRemote(v);
        }
        // local
        await _delete.call(DeleteVaccinsParams(vaccins: all, idsToDelete: ids));
      },
      rollback: (prev) => state = prev,
    );
  }

  void startSelection(String id) => state = state.copyWith(
    selectionMode: true, selectedIds: {...state.selectedIds, id},
  );
  void toggleSelection(String id) {
    final s = Set<String>.from(state.selectedIds);
    s.contains(id) ? s.remove(id) : s.add(id);
    state = state.copyWith(selectedIds: s, selectionMode: s.isNotEmpty);
  }
  void clearSelection() => state = state.copyWith(selectedIds: {}, selectionMode: false);
  void resetForNewUser() { clearActiveOperations(); state = const VaccinsState(); }
}
