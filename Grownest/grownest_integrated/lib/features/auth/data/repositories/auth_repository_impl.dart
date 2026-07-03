import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_ds.dart';
import '../datasources/auth_local_ds.dart';
import '../mappers/user_mapper.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../shared/services/token_service.dart';

/// ─────────────────────────────────────────────────────────────
/// AuthRepositoryImpl
/// ─────────────────────────────────────────────────────────────
/// Remote-first: كل العمليات تذهب للـ backend أولاً.
/// LocalDS يبقى كـ fallback للـ forgot-password offline فقط.
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDs;
  final AuthLocalDataSource  _localDs;
  final TokenService         _tokenService;
  final SharedPreferences    _prefs;

  const AuthRepositoryImpl({
    required AuthRemoteDataSource remoteDs,
    required AuthLocalDataSource  localDs,
    required TokenService         tokenService,
    required SharedPreferences    prefs,
  })  : _remoteDs     = remoteDs,
        _localDs      = localDs,
        _tokenService = tokenService,
        _prefs        = prefs;

  // ── LOGIN ─────────────────────────────────────────────────
  @override
  Future<UserEntity?> login(String email, String password) async {
    try {
      // 1. طلب JWT tokens
      await _remoteDs.login(email: email, password: password);
      // 2. جلب بيانات المستخدم
      final userData = await _remoteDs.getCurrentUser();
      final user     = UserMapper.fromJson(userData);
      // 3. حفظ بيانات المستخدم محلياً للـ offline
      await _cacheUser(user);
      return user;
    } catch (e) {
      debugPrint('AuthRepository.login error: $e');
      rethrow;
    }
  }

  // ── REGISTER ─────────────────────────────────────────────
  @override
  Future<bool> register(Map<String, dynamic> userData) async {
    try {
      await _remoteDs.register(
        email:      userData['email']?.toString()       ?? '',
        password:   userData['password']?.toString()    ?? '',
        rePassword: userData['re_password']?.toString() ?? userData['password']?.toString() ?? '',
        role:       userData['role']?.toString()        ?? 'client',
        name:       userData['name']?.toString(),
        phone:      userData['phone']?.toString(),
      );
      return true;
    } catch (e) {
      debugPrint('AuthRepository.register error: $e');
      rethrow;
    }
  }

  // ── LOGOUT ────────────────────────────────────────────────
  @override
  Future<void> logout() async {
    await _remoteDs.logout();
    await _prefs.remove(StorageKeys.currentUserKey);
  }

  // ── GET CURRENT USER ──────────────────────────────────────
  @override
  Future<UserEntity?> getCurrentUser() async {
    // من cache أولاً (سريع)
    final cached = _getCachedUser();
    if (cached != null) return cached;

    // ثم من API
    try {
      final userData = await _remoteDs.getCurrentUser();
      final user     = UserMapper.fromJson(userData);
      await _cacheUser(user);
      return user;
    } catch (_) {
      return null;
    }
  }

  // ── UPDATE USER ───────────────────────────────────────────
  @override
  Future<UserEntity?> updateUser(Map<String, dynamic> updates) async {
    try {
      final userData = await _remoteDs.updateProfile(updates);
      final user     = UserMapper.fromJson(userData);
      await _cacheUser(user);
      return user;
    } catch (e) {
      debugPrint('AuthRepository.updateUser error: $e');
      rethrow;
    }
  }

  // ── IS LOGGED IN ─────────────────────────────────────────
  @override
  Future<bool> isLoggedIn() => _tokenService.hasValidToken();

  // ── REFRESH TOKEN ─────────────────────────────────────────
  @override
  Future<String?> refreshToken() => _remoteDs.refreshAccessToken();

  // ── FORGOT PASSWORD (offline fallback) ────────────────────
  @override
  Future<Map<String, dynamic>?> sendResetCode(String input) =>
      _localDs.sendResetCode(input);

  @override
  Future<void> resetPassword(String userId, String newPassword) =>
      _localDs.resetPassword(userId, newPassword);

  // ── Cache helpers ─────────────────────────────────────────
  Future<void> _cacheUser(UserEntity user) async {
    try {
      final json = jsonEncode({
        'id':         user.id,
        'email':      user.email,
        'phone':      user.phone,
        'first_name': user.firstName,
        'last_name':  user.lastName,
        'name':       user.name,
        'role':       user.role,
        'is_active':  user.isActive,
        'is_approved':user.isApproved,
        'created_at': user.createdAt,
      });
      await _prefs.setString(StorageKeys.currentUserKey, json);
    } catch (e) {
      debugPrint('_cacheUser error: $e');
    }
  }

  UserEntity? _getCachedUser() {
    try {
      final raw = _prefs.getString(StorageKeys.currentUserKey);
      if (raw == null || raw.isEmpty) return null;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserMapper.fromJson(map);
    } catch (_) {
      return null;
    }
  }
}
