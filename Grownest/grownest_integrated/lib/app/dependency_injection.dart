import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../shared/services/auth_service.dart';
import '../shared/services/local_storage_service.dart';
import '../shared/services/token_service.dart';
import '../core/cache/cache_manager.dart';
import '../core/network/api_client.dart';
import '../core/sync/sync_queue.dart';
import '../core/sync/sync_manager.dart';
import '../features/transactions/data/datasources/prix_depense_local_ds.dart';
import '../features/transactions/data/datasources/depenses_local_ds.dart';

// ── Infrastructure Providers ──────────────────────────────────

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
      'sharedPreferencesProvider must be overridden in ProviderScope');
});

final localStorageProvider = Provider<LocalStorageService>((ref) {
  return LocalStorageService(ref.watch(sharedPreferencesProvider));
});

/// AuthService يبقى لـ offline/forgot-password فقط
final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(ref.watch(sharedPreferencesProvider));
});

/// TokenService — إدارة JWT tokens بأمان
final tokenServiceProvider = Provider<TokenService>((ref) {
  return TokenService();
});

/// ApiClient — HTTP client مع Bearer token injection تلقائي
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    tokenProvider: ref.watch(tokenServiceProvider),
  );
});

final cacheManagerProvider = Provider<CacheManager>((ref) {
  return CacheManager(ref.watch(localStorageProvider));
});

final prixDeposiLocalDsProvider = Provider<PrixDeposiLocalDataSource>((ref) {
  return PrixDeposiLocalDataSource(
    ref.watch(authServiceProvider),
    ref.watch(localStorageProvider),
  );
});

final depensesLocalDsProvider = Provider<DepensesLocalDataSource>((ref) {
  return DepensesLocalDataSource(
    ref.watch(authServiceProvider),
    ref.watch(localStorageProvider),
  );
});

// ── Offline-first Sync Infrastructure ────────────────────────
final syncQueueProvider   = Provider<SyncQueue>((ref) => SyncQueue());
final syncManagerProvider = Provider<SyncManager>((ref) =>
    SyncManager(ref.watch(syncQueueProvider)));
