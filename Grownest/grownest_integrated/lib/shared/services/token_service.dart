import 'package:shared_preferences/shared_preferences.dart';
import '../../core/network/api_client.dart';
import '../../core/constants/storage_keys.dart';

/// ─────────────────────────────────────────────────────────────
/// TokenService — JWT token management
/// Implements TokenProvider interface used by ApiClient.
/// Tokens stored in SharedPreferences (acceptable security for
/// web/mobile prototype; replace with flutter_secure_storage
/// for production).
/// ─────────────────────────────────────────────────────────────
class TokenService implements TokenProvider {
  TokenService();

  // ── SharedPreferences access (lazy) ───────────────────────
  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // ── GET TOKENS ────────────────────────────────────────────
  @override
  Future<String?> getAccessToken() async {
    final prefs = await _prefs;
    final token = prefs.getString(StorageKeys.accessToken);
    if (token == null || token.isEmpty) return null;
    return token;
  }

  @override
  Future<String?> getRefreshToken() async {
    final prefs = await _prefs;
    final token = prefs.getString(StorageKeys.refreshToken);
    if (token == null || token.isEmpty) return null;
    return token;
  }

  // ── SAVE TOKENS ───────────────────────────────────────────
  @override
  Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    final prefs = await _prefs;
    await prefs.setString(StorageKeys.accessToken,  access);
    await prefs.setString(StorageKeys.refreshToken, refresh);
  }

  Future<void> saveAccessToken(String access) async {
    final prefs = await _prefs;
    await prefs.setString(StorageKeys.accessToken, access);
  }

  // ── CLEAR TOKENS ──────────────────────────────────────────
  @override
  Future<void> clearTokens() async {
    final prefs = await _prefs;
    await prefs.remove(StorageKeys.accessToken);
    await prefs.remove(StorageKeys.refreshToken);
  }

  // ── VALIDITY CHECK ────────────────────────────────────────
  Future<bool> hasValidToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
