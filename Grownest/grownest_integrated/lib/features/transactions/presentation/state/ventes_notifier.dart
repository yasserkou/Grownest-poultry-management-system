import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/base/optimistic_notifier.dart';
import '../../../poulets/presentation/state/poulet_notifier.dart';
import '../../../poulets/presentation/state/hangar_notifier.dart';
import '../../data/datasources/ventes_local_ds.dart';
import '../../data/datasources/ventes_remote_ds.dart';
import '../../data/datasources/ventes_sold_ds.dart';
import '../../data/repositories/ventes_repository_impl.dart';
import '../../domain/entities/vente_entity.dart';
import '../../domain/repositories/ventes_repository.dart';
import '../../domain/usecases/add_vente_usecase.dart';
import '../../domain/usecases/init_ventes_usecase.dart';
import '../../domain/usecases/remove_vente_usecase.dart';
import '../state/finance_notifier.dart';
import 'ventes_state.dart';

// ── Infrastructure Providers ─────────────────────────────────
final ventesLocalDsProvider = Provider<VentesLocalDataSource>((ref) =>
    VentesLocalDataSource(
        ref.watch(authServiceProvider), ref.watch(localStorageProvider)));

final ventesRemoteDsProvider = Provider<VentesRemoteDataSource>((ref) =>
    VentesRemoteDataSource(ref.watch(apiClientProvider)));

// ✅ VentesSoldLocalDataSource registered in DI — no manual instantiation in UI
final ventesSoldLocalDsProvider = Provider<VentesSoldLocalDataSource>((ref) {
  final userId = ref.watch(authServiceProvider).getCurrentUserId() ?? 'guest';
  return VentesSoldLocalDataSource(ref.watch(localStorageProvider), userId);
});

final ventesRepositoryProvider = Provider<VentesRepository>((ref) =>
    VentesRepositoryImpl(
      ref.watch(ventesLocalDsProvider),
      ref.watch(ventesRemoteDsProvider),
    ));

final initVentesUseCaseProvider = Provider<InitVentesUseCase>((ref) =>
    InitVentesUseCase(ref.watch(ventesRepositoryProvider)));

final addVenteUseCaseProvider = Provider<AddVenteUseCase>((ref) =>
    AddVenteUseCase(ref.watch(ventesRepositoryProvider)));

final removeVenteUseCaseProvider = Provider<RemoveVenteUseCase>((ref) =>
    RemoveVenteUseCase(ref.watch(ventesRepositoryProvider)));

final ventesNotifierProvider =
    NotifierProvider<VentesNotifier, VentesState>(VentesNotifier.new);

// ============================================================
// VENTES NOTIFIER — all business logic here, UI reads only
// ============================================================
class VentesNotifier extends BaseOptimisticNotifier<VentesState> {
  @override
  VentesState build() => const VentesState.initial();

  static const _tagInit        = 'VentesNotifier.init';
  static const _tagAdd         = 'VentesNotifier.add';
  static const _tagRemove      = 'VentesNotifier.remove';
  static const _tagSell        = 'VentesNotifier.sell';

  VentesSoldLocalDataSource get _soldDs => ref.read(ventesSoldLocalDsProvider);

  double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  // ── INIT ─────────────────────────────────────────────────
  Future<void> init() async {
    if (state.isLoading || state.ventes.isNotEmpty) return;
    state = state.copyWith(isLoading: true);
    List<Map<String, dynamic>> raw = [];
    await safeLoad(
      tag:    _tagInit,
      load:   () async { raw = await ref.read(initVentesUseCaseProvider).call(); },
      onDone: () => state = VentesState(
          ventes: raw.map(VenteEntity.fromMap).toList()),
      onFail: (_) => state = const VentesState.initial(),
    );
  }

  Future<void> addVente(Map<String, dynamic> vente) async {
    final tempEntity = VenteEntity.fromMap({
      'id': 'temp_${DateTime.now().millisecondsSinceEpoch}',
      ...vente,
      'date': DateTime.now().toIso8601String(),
    });
    await optimisticUpdate(
      tag:        _tagAdd,
      guarded:    false,
      optimistic: () => state = state.copyWith(
          ventes: [tempEntity, ...state.ventes]),
      persist:    () => ref.read(addVenteUseCaseProvider).call(vente),
      rollback:   (prev) => state = prev,
    );
  }

  Future<void> removeVente(int index) async {
    if (index < 0 || index >= state.ventes.length) return;
    await optimisticUpdate(
      tag:        _tagRemove,
      optimistic: () => state = state.copyWith(
          ventes: [...state.ventes]..removeAt(index)),
      persist:    () => ref.read(removeVenteUseCaseProvider).call(index),
      rollback:   (prev) => state = prev,
    );
  }

  void resetForNewUser() {
    state = const VentesState.initial();
  }

  Future<List<Map<String, dynamic>>> getSoldLots() => _soldDs.getSoldLots();
  Future<void> removeSoldLot(String nom) => _soldDs.removeSoldLot(nom);
  Future<Map<String, dynamic>?> getLotProgress(String nom) => _soldDs.getLotProgress(nom);
  Future<({bool fullySold, Map<String, dynamic>? snapshot})> sellLot({
    required Map<String, dynamic> lot,
    required int    quantitySold,
    required int    bonusSold,
    required double amount,
    required int    currentSold,
    required int    currentBonus,
    required double currentSoldAmount,
    required double currentBonusAmount,
    required int    totalQuantity,
  }) async {
    if (quantitySold <= 0 && bonusSold <= 0) {
      return (fullySold: false, snapshot: null);
    }
    double prixBonus = 0;
    if (bonusSold > 0 && quantitySold > 0) {
      prixBonus = (amount / quantitySold) * bonusSold;
    }
    final newSold        = currentSold  + quantitySold;
    final newBonus       = currentBonus + bonusSold;
    final newSoldAmount  = currentSoldAmount  + amount;
    final newBonusAmount = currentBonusAmount + prixBonus;

    final finNot = ref.read(financeNotifierProvider.notifier);
    await finNot.addRevenue(amount);
    if (prixBonus > 0) await finNot.addLoss(prixBonus);
    // Refresh ledger from backend to ensure Finance screen is accurate
    finNot.loadFinance();

    await _soldDs.saveLotProgress((lot['nom'] ?? '').toString(), {
      'sold': newSold, 'bonus': newBonus,
      'soldAmount': newSoldAmount, 'bonusAmount': newBonusAmount,
    });

    final fullySold = newSold >= totalQuantity;
    Map<String, dynamic>? snapshot;

    if (fullySold) {
      snapshot = {
        ...lot,
        'sold': newSold, 'bonus': newBonus,
        'soldAmount': newSoldAmount, 'bonusAmount': newBonusAmount,
      };
      await _soldDs.addSoldLot(snapshot);
      final hangarId = (lot['hangarId'] ?? '').toString();
      await ref.read(pouletNotifierProvider.notifier)
          .removeLotByHangarId(hangarId.isEmpty ? '__none__' : hangarId);
      if (hangarId.isNotEmpty) {
        await ref.read(hangarNotifierProvider.notifier).clearHangar(hangarId);
      }
    }
    return (fullySold: fullySold, snapshot: snapshot);
  }

  List<VenteEntity> get ventes => state.ventes;
}
