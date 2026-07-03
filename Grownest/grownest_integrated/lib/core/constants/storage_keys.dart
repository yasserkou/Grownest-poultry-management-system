class StorageKeys {
  StorageKeys._();

  // ===== AUTH (JWT) =====
  /// access token — مخزن في flutter_secure_storage
  static const String accessToken    = 'access_token';
  /// refresh token — مخزن في flutter_secure_storage
  static const String refreshToken   = 'refresh_token';
  /// بيانات المستخدم الحالي (JSON) — shared_preferences
  static const String currentUserKey = 'current_user_data';

  // ===== LEGACY (local-only / offline fallback) =====
  static const String usersKey   = 'users';
  static const String tokenKey   = 'authToken';  // deprecated — استخدم accessToken

  // ===== PER-USER (factory) — cache محلي =====
  static String poulets(String userId)    => 'poulets_$userId';
  static String alerts(String userId)     => 'alerts_$userId';
  static String finance(String userId)    => 'finance_$userId';
  static String factures(String userId)   => 'factures_$userId';
  static String prixDeposi(String userId) => 'prix_deposi_$userId';
  static String ventes(String userId)     => 'ventes_$userId';
  static String marketAds(String userId)  => 'market_ads_$userId';
  static String employees(String userId)  => 'employees_$userId';
  static String hangars(String userId)    => 'hangars_$userId';

  // ===== BREED TYPES (global — synced from admin) =====
  static const String breedTypes = 'breed_types';
}
