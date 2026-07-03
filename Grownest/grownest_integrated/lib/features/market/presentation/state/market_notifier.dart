import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/base/optimistic_notifier.dart';
import '../../data/datasources/market_local_ds.dart';
import '../../data/datasources/vente_remote_ds.dart';
import '../../data/repositories/market_repository_impl.dart';
import '../../domain/entities/market_entity.dart';
import '../../domain/repositories/market_repository.dart';
import '../../domain/usecases/add_ad_usecase.dart';
import '../../domain/usecases/init_market_usecase.dart';
import '../../domain/usecases/remove_ad_usecase.dart';
import '../../domain/usecases/toggle_favorite_usecase.dart';
import '../../domain/usecases/update_ad_usecase.dart';
import '../../../auth/presentation/state/auth_notifier.dart';

class MarketState {
  final List<MarketEntity> ads;
  final bool isLoading;
  const MarketState({this.ads = const [], this.isLoading = false});
  MarketState copyWith({List<MarketEntity>? ads, bool? isLoading}) =>
      MarketState(
          ads: ads ?? this.ads, isLoading: isLoading ?? this.isLoading);
}

// ============================================================
// INFRASTRUCTURE PROVIDERS
// ============================================================

final marketLocalDsProvider = Provider<MarketLocalDataSource>((ref) =>
    MarketLocalDataSource(
        ref.watch(authServiceProvider), ref.watch(localStorageProvider)));

final marketRemoteDsProvider = Provider<MarketRemoteDataSource>((ref) =>
    MarketRemoteDataSource(ref.watch(apiClientProvider)));

final marketRepositoryProvider = Provider<MarketRepository>((ref) =>
    MarketRepositoryImpl(
      ref.watch(marketLocalDsProvider),
      ref.watch(marketRemoteDsProvider),
    ));

final initMarketUseCaseProvider = Provider<InitMarketUseCase>((ref) =>
    InitMarketUseCase(ref.watch(marketRepositoryProvider)));

final addAdUseCaseProvider = Provider<AddAdUseCase>((ref) =>
    AddAdUseCase(ref.watch(marketRepositoryProvider)));

final updateAdUseCaseProvider = Provider<UpdateAdUseCase>((ref) =>
    UpdateAdUseCase(ref.watch(marketRepositoryProvider)));

final removeAdUseCaseProvider = Provider<RemoveAdUseCase>((ref) =>
    RemoveAdUseCase(ref.watch(marketRepositoryProvider)));

final toggleFavoriteUseCaseProvider = Provider<ToggleFavoriteUseCase>((ref) =>
    ToggleFavoriteUseCase(ref.watch(marketRepositoryProvider)));

final marketNotifierProvider =
    NotifierProvider<MarketNotifier, MarketState>(MarketNotifier.new);

// ============================================================
// MARKET NOTIFIER — BaseOptimisticNotifier
// ✅ لا DS، لا Repository — UseCases فقط
// ============================================================

class MarketNotifier extends BaseOptimisticNotifier<MarketState> {
  @override
  MarketState build() => const MarketState();

  static const _tagInit   = 'MarketNotifier.init';
  static const _tagAdd    = 'MarketNotifier.add';
  static const _tagUpdate = 'MarketNotifier.update';
  static const _tagRemove = 'MarketNotifier.remove';
  static const _tagFav    = 'MarketNotifier.toggleFav';

  String get _userType => ref.read(authNotifierProvider).user?.type ?? 'buyer';

  // ── INIT ─────────────────────────────────────────────────────
  Future<void> init() async {
    if (state.isLoading || state.ads.isNotEmpty) return;
    state = state.copyWith(isLoading: true);
    List<Map<String, dynamic>> raw = [];
    await safeLoad(
      tag:    _tagInit,
      load:   () async { raw = await ref.read(initMarketUseCaseProvider).call(_userType); },
      onDone: () => state = MarketState(ads: raw.map(MarketEntity.fromMap).toList()),
      onFail: (_) => state = const MarketState(),
    );
  }

  Future<void> forceReload() async {
    state = state.copyWith(isLoading: true);
    List<Map<String, dynamic>> raw = [];
    await safeLoad(
      tag:    _tagInit,
      load:   () async { raw = await ref.read(initMarketUseCaseProvider).call(_userType); },
      onDone: () => state = MarketState(ads: raw.map(MarketEntity.fromMap).toList()),
      onFail: (_) => state = const MarketState(),
    );
  }

  // ── ADD SALE — Two-phase ─────────────────────────────────────
  Future<void> addSale({
    required String title, required int quantity, required double price,
    String? ownerId, String? imagePath, String? location,
    String? phone, double? lat, double? lng,
  }) async {
    if (quantity <= 0 || price < 0) return;
    final tempId = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempEntity = MarketEntity(
      id: tempId, title: title, quantity: quantity.toDouble(), price: price,
      total: quantity * price, date: DateTime.now().toIso8601String(),
      ownerId: ownerId ?? '', imagePath: imagePath, location: location,
      phone: phone, lat: lat, lng: lng,
    );

    final result = await optimisticUpdate(
      tag:        _tagAdd,
      guarded:    false,
      optimistic: () => state = state.copyWith(ads: [tempEntity, ...state.ads]),
      persist:    () => ref.read(addAdUseCaseProvider).call(tempEntity.toMap()),
      rollback:   (prev) => state = prev,
    );

    if (result is OptimisticSuccess) {
      List<Map<String, dynamic>> raw = [];
      await safeLoad(
        tag:    '$_tagInit.refresh',
        load:   () async { raw = await ref.read(initMarketUseCaseProvider).call(_userType); },
        onDone: () => state = MarketState(ads: raw.map(MarketEntity.fromMap).toList()),
      );
    }
  }

  // ── UPDATE SALE ──────────────────────────────────────────────
  Future<void> updateSale(String id, {
    required String title, required int quantity, required double price,
    String? imagePath, String? location, String? phone, double? lat, double? lng,
  }) async {
    if (quantity <= 0 || price < 0) return;
    final idx = state.ads.indexWhere((a) => a.id == id);
    if (idx < 0) return;
    final updated = state.ads[idx].copyWith(
      title: title, quantity: quantity.toDouble(), price: price,
      total: quantity * price, imagePath: imagePath, location: location,
      phone: phone, lat: lat, lng: lng,
    );
    final newList = [...state.ads];
    newList[idx] = updated;
    await optimisticUpdate(
      tag:        _tagUpdate,
      guarded:    false,
      optimistic: () => state = state.copyWith(ads: newList),
      persist:    () => ref.read(updateAdUseCaseProvider).call(
          UpdateAdParams(id: id, data: updated.toMap())),
      rollback: (prev) => state = prev,
    );
  }

  // ── REMOVE SALE ──────────────────────────────────────────────
  Future<void> removeSale(String id) async {
    await optimisticUpdate(
      tag:        _tagRemove,
      optimistic: () => state = state.copyWith(
          ads: state.ads.where((a) => a.id != id).toList()),
      persist:    () => ref.read(removeAdUseCaseProvider).call(id),
      rollback:   (prev) => state = prev,
    );
  }

  // ── TOGGLE FAVORITE ──────────────────────────────────────────
  Future<void> toggleFavorite(String id) async {
    final idx = state.ads.indexWhere((a) => a.id == id);
    if (idx < 0) return;
    final newList = [...state.ads];
    newList[idx] = newList[idx].copyWith(isFav: !newList[idx].isFav);
    await optimisticUpdate(
      tag:        _tagFav,
      guarded:    false,
      optimistic: () => state = state.copyWith(ads: newList),
      persist:    () => ref.read(toggleFavoriteUseCaseProvider).call(id),
      rollback:   (prev) => state = prev,
    );
  }

  void resetForNewUser() { clearActiveOperations(); state = const MarketState(); }

  bool get isLoading  => state.isLoading;
  List<MarketEntity> get ads       => state.ads;
  List<MarketEntity> get favorites => state.ads.where((a) => a.isFav).toList();
  double get totalSales => state.ads.fold(0.0, (s, a) => s + a.total);
}
