import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/base/optimistic_notifier.dart';
import '../../data/datasources/poulet_local_ds.dart';
import '../../data/datasources/poulet_remote_ds.dart';
import '../../data/repositories/poulet_repository_impl.dart';
import '../../domain/entities/poulet.dart';
import '../../domain/repositories/poulet_repository.dart';
import '../../domain/usecases/add_poulet.dart';
import '../../domain/usecases/get_poulets.dart';
import '../../domain/usecases/mortality_usecase.dart';
import 'poulet_state.dart';

// ── Providers ─────────────────────────────────────────────────
final pouletLocalDsProvider = Provider<PouletLocalDataSource>((ref) =>
    PouletLocalDataSource(
        ref.watch(authServiceProvider), ref.watch(localStorageProvider)));

final pouletRemoteDsProvider = Provider<PouletRemoteDataSource>((ref) =>
    PouletRemoteDataSource(ref.watch(apiClientProvider)));

final pouletRepositoryProvider = Provider<PouletRepository>((ref) =>
    PouletRepositoryImpl(
        ref.watch(pouletLocalDsProvider), ref.watch(pouletRemoteDsProvider)));

final getPouletsUseCaseProvider = Provider<GetPouletsUseCase>((ref) =>
    GetPouletsUseCase(ref.watch(pouletRepositoryProvider)));

final addPouletUseCaseProvider = Provider<AddPouletUseCase>((ref) =>
    AddPouletUseCase(ref.watch(pouletRepositoryProvider)));

final mortalityUseCaseProvider = Provider<MortalityUseCase>((ref) =>
    MortalityUseCase(ref.watch(pouletRepositoryProvider)));

final pouletNotifierProvider =
    NotifierProvider<PouletNotifier, PouletState>(PouletNotifier.new);

// ── Notifier ──────────────────────────────────────────────────
class PouletNotifier extends BaseOptimisticNotifier<PouletState> {
  @override
  PouletState build() => const PouletState.initial();

  static const _tagLoad      = 'PouletNotifier.load';
  static const _tagAdd       = 'PouletNotifier.add';
  static const _tagRemove    = 'PouletNotifier.remove';
  static const _tagRemoveH   = 'PouletNotifier.removeByHangar';
  static const _tagUpdate    = 'PouletNotifier.update';
  static const _tagMortality = 'PouletNotifier.mortality';
  static const _tagSave      = 'PouletNotifier.save';

  List<PouletEntity> _fromDs() =>
      ref.read(pouletLocalDsProvider).lots
          .map(PouletEntity.fromMap)
          .toList();

  int _calcJour(String date) {
    final start = DateTime.tryParse(date);
    if (start == null) return 0;
    return DateTime.now().difference(start).inDays;
  }

  // ── LOAD ─────────────────────────────────────────────────────
  Future<void> loadLots() async {
    if (state.isLoading || state.isLoaded) return;
    state = const PouletState.loading();
    List<Map<String, dynamic>> raw = [];
    await safeLoad(
      tag:    _tagLoad,
      load:   () async => raw = await ref.read(getPouletsUseCaseProvider).call(),
      onDone: () => state = PouletState(
          status: PouletStatus.loaded,
          entities: raw.map(PouletEntity.fromMap).toList()),
      onFail: (f) => state = PouletState(
          status: PouletStatus.error, error: f.message),
    );
  }

  Future<void> forceReload() async {
    state = const PouletState.loading();
    List<Map<String, dynamic>> raw = [];
    await safeLoad(
      tag:    _tagLoad,
      load:   () async => raw = await ref.read(getPouletsUseCaseProvider).call(),
      onDone: () => state = PouletState(
          status: PouletStatus.loaded,
          entities: raw.map(PouletEntity.fromMap).toList()),
      onFail: (f) => state = PouletState(
          status: PouletStatus.error, error: f.message),
    );
  }

  // ── ADD ───────────────────────────────────────────────────────
  Future<void> addLot(Map<String, dynamic> raw) async {
    final entity = PouletEntity.fromMap(raw);
    Map<String, dynamic>? createdMap;
    final result = await optimisticUpdate(
      tag:        _tagAdd,
      optimistic: () => state = state.copyWith(
          status: PouletStatus.loaded,
          entities: [...state.entities, entity]),
      persist: () async {
        createdMap = await ref.read(addPouletUseCaseProvider).call(raw);
      },
      rollback: (prev) => state = prev,
    );

    if (result is OptimisticSuccess && createdMap != null) {
      final real = PouletEntity.fromMap(createdMap!);
      final list = [...state.entities];
      final idx  = list.indexWhere((e) => e.id == entity.id && e.nom == entity.nom);
      if (idx >= 0) {
        list[idx] = real;
      } else {
        list.add(real);
      }
      state = state.copyWith(entities: list);
    }
  }

  // ── REMOVE ───────────────────────────────────────────────────
  Future<void> removeLot(int index) async {
    if (index < 0 || index >= state.entities.length) return;
    await optimisticUpdate(
      tag:        _tagRemove,
      optimistic: () => state = state.copyWith(
          entities: [...state.entities]..removeAt(index)),
      persist:    () => ref.read(pouletRepositoryProvider).removeLot(index),
      rollback:   (prev) => state = prev,
    );
  }

  // ── REMOVE BY HANGAR ─────────────────────────────────────────
  Future<void> removeLotByHangarId(String hangarId) async {
    await optimisticUpdate(
      tag:        _tagRemoveH,
      optimistic: () => state = state.copyWith(
          entities: state.entities
              .where((e) => e.hangarId != hangarId)
              .toList()),
      persist:    () => ref
          .read(pouletRepositoryProvider)
          .removeLotByHangarId(hangarId),
      rollback: (prev) => state = prev,
    );
  }

  // ── UPDATE ───────────────────────────────────────────────────
  Future<void> updateLotByNom(Map<String, dynamic> raw) async {
    final nom     = raw['nom'];
    final idx     = state.entities.indexWhere((e) => e.nom == nom);
    if (idx < 0) return;
    final updated = PouletEntity.fromMap(raw);
    await optimisticUpdate(
      tag:        _tagUpdate,
      guarded:    false,
      optimistic: () {
        final list = [...state.entities];
        list[idx] = updated;
        state = state.copyWith(entities: list);
      },
      persist: () async {
        await ref.read(pouletRepositoryProvider).updateLotByNom(raw);
      },
      rollback: (prev) => state = prev,
    );
  }

  // ── MORTALITY ────────────────────────────────────────────────
  Future<void> addMortality({
    required PouletEntity lot,
    required int mortsToday,
  }) async {
    final idx = state.entities.indexWhere((e) => e.nom == lot.nom);
    if (idx < 0) return;

    final newMorts = (lot.morts + mortsToday).clamp(0, lot.nombre);
    final newPct   = lot.nombre > 0
        ? ((newMorts / lot.nombre) * 100).clamp(0.0, 100.0) : 0.0;
    final jour     = _calcJour(lot.date);

    final updated = lot.copyWith(
      morts:          newMorts,
      mortPercentage: newPct,
      jour:           jour,
    );
    final raw = updated.toMap();

    await optimisticUpdate(
      tag: _tagMortality,
      optimistic: () {
        final list = [...state.entities];
        list[idx] = updated;
        state = state.copyWith(entities: list);
      },
      persist: () async {
        await ref.read(pouletRepositoryProvider).updateLotByNom(raw);
      },
      rollback: (prev) => state = prev,
    );
  }

  // ── SAVE ─────────────────────────────────────────────────────
  Future<void> saveLots() async {
    await safePersist(
      tag:     _tagSave,
      persist: () => ref.read(pouletRepositoryProvider).saveLots(),
    );
    state = state.copyWith(entities: _fromDs());
  }

  // ── RESET ────────────────────────────────────────────────────
  void resetForNewUser() {
    clearActiveOperations();
    ref.read(pouletRepositoryProvider).resetForNewUser();
    state = const PouletState.initial();
  }

  List<PouletEntity> get entities => state.entities;
}
