import 'dart:convert';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/storage_keys.dart';

/// ─────────────────────────────────────────────────────────────
/// AuthService — Local user management (offline fallback only)
/// ─────────────────────────────────────────────────────────────
/// Used by:
///   • AuthLocalDataSource  — local login/register fallback
///   • VerifyResetCodeUseCase — forgot-password code verification
///   • All local data sources — getCurrentUserId() per-user keys
///
/// ⚠️  Primary auth flow uses AuthRemoteDataSource (JWT/Djoser).
///     This service is ONLY for:
///       1. Per-user storage key isolation (getCurrentUserId)
///       2. Forgot-password offline fallback
///       3. Local user cache read (getCurrentUser)
/// ─────────────────────────────────────────────────────────────
class AuthService {
  final SharedPreferences _prefs;
  AuthService(this._prefs);

  // ── CURRENT USER ──────────────────────────────────────────
  /// Returns the cached user map (from JWT login cache), or null
  Map<String, dynamic>? getCurrentUser() {
    final raw = _prefs.getString(StorageKeys.currentUserKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      return null;
    }
  }

  /// Returns the current user's id as a string, or null
  String? getCurrentUserId() {
    final user = getCurrentUser();
    if (user == null) return null;
    final id = user['id'];
    if (id == null) return null;
    return id.toString();
  }

  // ── IS LOGGED IN ──────────────────────────────────────────
  bool isLoggedIn() {
    final token = _prefs.getString(StorageKeys.accessToken);
    return token != null && token.isNotEmpty;
  }

  // ── LOCAL LOGIN (offline fallback) ────────────────────────
  /// Used only when network is unavailable. Primary login uses JWT.
  Future<Map<String, dynamic>?> login(String input, String password) async {
    final usersRaw = _prefs.getString(StorageKeys.usersKey);
    if (usersRaw == null) return null;
    final List users = jsonDecode(usersRaw) as List;
    for (final u in users) {
      final user = Map<String, dynamic>.from(u as Map);
      if ((user['email'] == input || user['phone'] == input) &&
          user['password'] == password) {
        await _prefs.setString(StorageKeys.currentUserKey, jsonEncode(user));
        return user;
      }
    }
    return null;
  }

  // ── LOCAL REGISTER (offline fallback) ─────────────────────
  Future<bool> registerUser(Map<String, dynamic> userData) async {
    final usersRaw = _prefs.getString(StorageKeys.usersKey) ?? '[]';
    final List users = jsonDecode(usersRaw) as List;
    final newUser = {
      ...userData,
      'id': DateTime.now().millisecondsSinceEpoch,
      'resetCode': null,
    };
    users.add(newUser);
    await _prefs.setString(StorageKeys.usersKey, jsonEncode(users));
    return true;
  }

  // ── LOGOUT ────────────────────────────────────────────────
  Future<void> logout() async {
    await _prefs.remove(StorageKeys.currentUserKey);
    await _prefs.remove(StorageKeys.accessToken);
    await _prefs.remove(StorageKeys.refreshToken);
  }

  // ── UPDATE USER ───────────────────────────────────────────
  Future<void> updateUser(Map<String, dynamic> updatedUser) async {
    await _prefs.setString(
        StorageKeys.currentUserKey, jsonEncode(updatedUser));
  }

  // ── FORGOT PASSWORD (offline) ─────────────────────────────
  Future<Map<String, dynamic>?> sendResetCode(String input) async {
    final usersRaw = _prefs.getString(StorageKeys.usersKey);
    if (usersRaw == null) return null;
    final List users = jsonDecode(usersRaw) as List;
    for (int i = 0; i < users.length; i++) {
      final user = Map<String, dynamic>.from(users[i] as Map);
      if (user['email'] == input || user['phone'] == input) {
        final code = (100000 + Random().nextInt(900000)).toString();
        user['resetCode'] = code;
        users[i] = user;
        await _prefs.setString(StorageKeys.usersKey, jsonEncode(users));
        return {'userId': user['id'].toString(), 'code': code};
      }
    }
    return null;
  }

  Future<bool> verifyResetCode(String userId, String enteredCode) async {
    final usersRaw = _prefs.getString(StorageKeys.usersKey);
    if (usersRaw == null) return false;
    final List users = jsonDecode(usersRaw) as List;
    for (final u in users) {
      final user = Map<String, dynamic>.from(u as Map);
      if (user['id'].toString() == userId &&
          user['resetCode']?.toString() == enteredCode) {
        return true;
      }
    }
    return false;
  }

  Future<void> resetPassword(String userId, String newPassword) async {
    final usersRaw = _prefs.getString(StorageKeys.usersKey);
    if (usersRaw == null) return;
    final List users = jsonDecode(usersRaw) as List;
    for (int i = 0; i < users.length; i++) {
      final user = Map<String, dynamic>.from(users[i] as Map);
      if (user['id'].toString() == userId) {
        user['password']  = newPassword;
        user['resetCode'] = null;
        users[i] = user;
        await _prefs.setString(StorageKeys.usersKey, jsonEncode(users));
        return;
      }
    }
  }
}
