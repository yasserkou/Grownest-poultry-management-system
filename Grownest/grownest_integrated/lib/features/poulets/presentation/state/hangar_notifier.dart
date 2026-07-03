import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/base/optimistic_notifier.dart';
import '../../data/datasources/hangar_local_ds.dart';
import '../../data/repositories/hangar_repository_impl.dart';
import '../../data/datasources/hangar_remote_ds.dart';
import '../../domain/entities/hangar_entity.dart';
import '../../domain/repositories/hangar_repository.dart';
import '../../domain/usecases/add_hangar_usecase.dart';
import '../../domain/usecases/clear_hangar_usecase.dart';
import '../../domain/usecases/load_hangars_usecase.dart';
import '../../domain/usecases/mark_hangar_full_usecase.dart';
import '../../domain/usecases/remove_hangar_usecase.dart';
import '../../domain/usecases/rename_hangar_usecase.dart';
import '../../domain/usecases/reset_hangar_usecase.dart';

class HangarState {
  final List<HangarEntity> hangars;
  final bool isLoading;
  const HangarState({this.hangars = const [], this.isLoading = false});
  HangarState copyWith({List<HangarEntity>? hangars, bool? isLoading}) =>
      HangarState(
          hangars:   hangars   ?? this.hangars,
          isLoading: isLoading ?? this.isLoading);
}

// ── Providers ────────────────────────────────────────────────
final hangarLocalDsProvider = Provider<HangarLocalDataSource>((ref) =>
    HangarLocalDataSource(
        ref.watch(authServiceProvider), ref.watch(localStorageProvider)));

final hangarRepositoryProvider = Provider<HangarRepository>((ref) =>
    HangarRepositoryImpl(
    ref.watch(hangarLocalDsProvider),
    HangarRemoteDataSource(ref.watch(apiClientProvider)),
  ));

final loadHangarsUseCaseProvider = Provider<LoadHangarsUseCase>((ref) =>
    LoadHangarsUseCase(ref.watch(hangarRepositoryProvider)));
final addHangarUseCaseProvider = Provider<AddHangarUseCase>((ref) =>
    AddHangarUseCase(ref.watch(hangarRepositoryProvider)));
final removeHangarUseCaseProvider = Provider<RemoveHangarUseCase>((ref) =>
    RemoveHangarUseCase(ref.watch(hangarRepositoryProvider)));
final renameHangarUseCaseProvider = Provider<RenameHangarUseCase>((ref) =>
    RenameHangarUseCase(ref.watch(hangarRepositoryProvider)));
final markHangarFullUseCaseProvider = Provider<MarkHangarFullUseCase>((ref) =>
    MarkHangarFullUseCase(ref.watch(hangarRepositoryProvider)));
final clearHangarUseCaseProvider = Provider<ClearHangarUseCase>((ref) =>
    ClearHangarUseCase(ref.watch(hangarRepositoryProvider)));
final resetHangarUseCaseProvider = Provider<ResetHangarUseCase>((ref) =>
    ResetHangarUseCase(ref.watch(hangarRepositoryProvider)));

final hangarNotifierProvider =
    NotifierProvider<HangarNotifier, HangarState>(HangarNotifier.new);

// ── Notifier ─────────────────────────────────────────────────
class HangarNotifier extends BaseOptimisticNotifier<HangarState> {
  @override
  HangarState build() => const HangarState();

  static const _tagLoad   = 'HangarNotifier.load';
  static const _tagAdd    = 'HangarNotifier.add';
  static const _tagRemove = 'HangarNotifier.remove';
  static const _tagRename = 'HangarNotifier.rename';
  static const _tagFull   = 'HangarNotifier.markFull';
  static const _tagClear  = 'HangarNotifier.clear';

  Future<void> loadHangars() async {
    if (state.isLoading || state.hangars.isNotEmpty) return;
    state = state.copyWith(isLoading: true);
    List<Map<String, dynamic>> raw = [];
    await safeLoad(
      tag:    _tagLoad,
      load:   () async { raw = await ref.read(loadHangarsUseCaseProvider).call(); },
      onDone: () => state = HangarState(
          hangars: raw.map(HangarEntity.fromMap).toList()),
      onFail: (_) => state = state.copyWith(isLoading: false),
    );
  }

  Future<void> forceReload() async {
    state = state.copyWith(isLoading: true);
    List<Map<String, dynamic>> raw = [];
    await safeLoad(
      tag:    _tagLoad,
      load:   () async { raw = await ref.read(loadHangarsUseCaseProvider).call(); },
      onDone: () => state = HangarState(
          hangars: raw.map(HangarEntity.fromMap).toList()),
      onFail: (_) => state = state.copyWith(isLoading: false),
    );
  }

  Future<void> addHangar(String nom, int capacite) async {
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempH  = HangarEntity(id: tempId, nom: nom.trim(), capacite: capacite);
    Map<String, dynamic>? realMap;

    final result = await optimisticUpdate(
      tag:        _tagAdd,
      optimistic: () => state = state.copyWith(
          hangars: [...state.hangars, tempH]),
      persist:    () async {
        realMap = await ref.read(addHangarUseCaseProvider).call(nom, capacite);
      },
      rollback:   (prev) => state = prev,
    );

    if (result is OptimisticSuccess && realMap != null) {
      final real = HangarEntity.fromMap(realMap!);
      state = state.copyWith(
          hangars: state.hangars
              .map((h) => h.id == tempId ? real : h)
              .toList());
    }
  }

  Future<void> removeHangar(String id) async {
    await optimisticUpdate(
      tag:        _tagRemove,
      optimistic: () => state = state.copyWith(
          hangars: state.hangars.where((h) => h.id != id).toList()),
      persist:    () => ref.read(removeHangarUseCaseProvider).call(id),
      rollback:   (prev) => state = prev,
    );
  }

  Future<void> renameHangar(String id, String newNom) async {
    await optimisticUpdate(
      tag:        _tagRename,
      guarded:    false,
      optimistic: () => state = state.copyWith(
          hangars: state.hangars
              .map((h) => h.id == id ? h.copyWith(nom: newNom.trim()) : h)
              .toList()),
      persist:    () => ref.read(renameHangarUseCaseProvider).call(id, newNom),
      rollback:   (prev) => state = prev,
    );
  }

  Future<void> markFull(String hangarId) async {
    await optimisticUpdate(
      tag:        _tagFull,
      guarded:    false,
      optimistic: () => state = state.copyWith(
          hangars: state.hangars
              .map((h) => h.id == hangarId ? h.copyWith(isFull: true) : h)
              .toList()),
      persist:    () => ref.read(markHangarFullUseCaseProvider).call(hangarId),
      rollback:   (prev) => state = prev,
    );
  }

  Future<void> clearHangar(String hangarId) async {
    await optimisticUpdate(
      tag:        _tagClear,
      guarded:    false,
      optimistic: () => state = state.copyWith(
          hangars: state.hangars
              .map((h) => h.id == hangarId ? h.copyWith(isFull: false) : h)
              .toList()),
      persist:    () => ref.read(clearHangarUseCaseProvider).call(hangarId),
      rollback:   (prev) => state = prev,
    );
  }

  // ── Capacity helpers ──────────────────────────────────────

  /// مجموع الدجاج في الـ hangar من الـ lots الحالية
  int occupesInHangar(String hangarId, List<dynamic> allLots) {
    return allLots
        .where((l) => l.hangarId == hangarId)
        .fold<int>(0, (sum, l) => sum + (l.nombre as int));
  }

  /// هل يمكن إضافة lot بهذا العدد لهذا الـ hangar؟
  bool canAddLot(String hangarId, int nombrePoulets, List<dynamic> allLots) {
    final hangar = state.hangars.firstWhere(
      (h) => h.id == hangarId,
      orElse: () => const HangarEntity(id: '', nom: '', capacite: 0),
    );
    if (hangar.isFull || hangar.capacite == 0) return false;
    final occupes = occupesInHangar(hangarId, allLots);
    return (occupes + nombrePoulets) <= hangar.capacite;
  }

  /// عدد الأماكن المتبقية
  int placesLibres(String hangarId, List<dynamic> allLots) {
    final hangar = state.hangars.firstWhere(
      (h) => h.id == hangarId,
      orElse: () => const HangarEntity(id: '', nom: '', capacite: 0),
    );
    final occupes = occupesInHangar(hangarId, allLots);
    return (hangar.capacite - occupes).clamp(0, hangar.capacite);
  }

  /// الـ hangars التي لديها مكان متاح (لم تُباع ولم تمتلئ)
  List<HangarEntity> availableHangars(List<dynamic> allLots) {
    return state.hangars.where((h) {
      if (h.isFull) return false;
      if (h.capacite == 0) return true; // بدون سعة محددة → متاح
      final occupes = occupesInHangar(h.id, allLots);
      return occupes < h.capacite;
    }).toList();
  }

  bool isHangarFull(String hangarId) =>
      state.hangars.any((h) => h.id == hangarId && h.isFull);

  Future<void> resetForNewUser() async {
    clearActiveOperations();
    await ref.read(resetHangarUseCaseProvider).call();
    state = const HangarState();
  }

  List<HangarEntity> get hangars => state.hangars;
}
