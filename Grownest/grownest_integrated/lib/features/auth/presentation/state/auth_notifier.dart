import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../app/dependency_injection.dart';
import '../../data/datasources/auth_local_ds.dart';
import '../../data/datasources/auth_remote_ds.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/get_current_user.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import '../../domain/usecases/reset_password_usecase.dart';
import '../../domain/usecases/send_reset_code_usecase.dart';
import '../../domain/usecases/verify_reset_code_usecase.dart';
import '../../../../core/errors/api_exceptions.dart';
import 'auth_state.dart';

// ============================================================
// PROVIDERS — dependency chain
// ============================================================

final authRemoteDsProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(
    apiClient:    ref.watch(apiClientProvider),
    tokenService: ref.watch(tokenServiceProvider),
  );
});

final authLocalDsProvider = Provider<AuthLocalDataSource>((ref) {
  return AuthLocalDataSource(ref.watch(authServiceProvider));
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(
    remoteDs:     ref.watch(authRemoteDsProvider),
    localDs:      ref.watch(authLocalDsProvider),
    tokenService: ref.watch(tokenServiceProvider),
    prefs:        ref.watch(sharedPreferencesProvider),
  );
});

final loginUseCaseProvider = Provider<LoginUseCase>((ref) =>
    LoginUseCase(ref.watch(authRepositoryProvider)));

final registerUseCaseProvider = Provider<RegisterUseCase>((ref) =>
    RegisterUseCase(ref.watch(authRepositoryProvider)));

final logoutUseCaseProvider = Provider<LogoutUseCase>((ref) =>
    LogoutUseCase(ref.watch(authRepositoryProvider)));

final getCurrentUserProvider = Provider<GetCurrentUser>((ref) =>
    GetCurrentUser(ref.watch(authRepositoryProvider)));

final verifyResetCodeUseCaseProvider = Provider<VerifyResetCodeUseCase>((ref) =>
    VerifyResetCodeUseCase(ref.watch(authServiceProvider)));

final sendResetCodeUseCaseProvider = Provider<SendResetCodeUseCase>((ref) =>
    SendResetCodeUseCase(ref.watch(authRepositoryProvider)));

final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>((ref) =>
    ResetPasswordUseCase(ref.watch(authRepositoryProvider)));

// ============================================================
// AUTH NOTIFIER
// ============================================================

final authNotifierProvider =
    NotifierProvider<AuthNotifier, AuthState>(AuthNotifier.new);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    // فحص token موجود + بيانات مخزنة عند بدء التطبيق
    _checkAuthOnStartup();
    return const AuthState.initial();
  }

  /// فحص غير متزامن عند startup
  Future<void> _checkAuthOnStartup() async {
    final isLoggedIn = await ref.read(authRepositoryProvider).isLoggedIn();
    if (!isLoggedIn) {
      state = const AuthState.unauthenticated();
      return;
    }
    // جلب بيانات المستخدم
    final user = await ref.read(authRepositoryProvider).getCurrentUser();
    if (user != null) {
      state = AuthState.authenticated(user);
    } else {
      state = const AuthState.unauthenticated();
    }
  }

  // ── LOGIN ─────────────────────────────────────────────────
  Future<bool> login(String input, String password) async {
    if (state.isLoading) return false;
    state = const AuthState.loading();
    try {
      final user = await ref.read(loginUseCaseProvider).call(
        LoginParams(input: input, password: password),
      );
      if (user != null) {
        state = AuthState.authenticated(user);
        return true;
      }
      state = AuthState.error('Email ou mot de passe incorrect');
      return false;
    } on UnauthorizedException {
      state = AuthState.error('Email ou mot de passe incorrect');
      return false;
    } on BadRequestException catch (e) {
      state = AuthState.error(e.userMessage);
      return false;
    } on NetworkException {
      state = AuthState.error('Pas de connexion internet');
      return false;
    } catch (e) {
      state = AuthState.error('Erreur de connexion. Réessayez.');
      return false;
    }
  }

  // ── REGISTER ─────────────────────────────────────────────
  Future<bool> register(Map<String, dynamic> userData) async {
    if (state.isLoading) return false;
    state = const AuthState.loading();
    try {
      await ref.read(registerUseCaseProvider).call(userData);
      state = const AuthState.unauthenticated();
      return true;
    } on BadRequestException catch (e) {
      state = AuthState.error(e.userMessage);
      return false;
    } on NetworkException {
      state = AuthState.error('Pas de connexion internet');
      return false;
    } catch (e) {
      state = AuthState.error("Erreur lors de l'inscription.");
      return false;
    }
  }

  // ── LOGOUT ────────────────────────────────────────────────
  Future<void> logout() async {
    await ref.read(logoutUseCaseProvider).call();
    state = const AuthState.unauthenticated();
  }

  // ── UPDATE USER ───────────────────────────────────────────
  Future<void> updateUser(Map<String, dynamic> updates) async {
    try {
      final user = await ref.read(authRepositoryProvider).updateUser(updates);
      if (user != null) state = AuthState.authenticated(user);
    } catch (e) {
      // لا نُغيّر الـ state — فشل صامت
    }
  }

  // ── REFRESH TOKEN ─────────────────────────────────────────
  Future<bool> refreshToken() async {
    final newToken = await ref.read(authRepositoryProvider).refreshToken();
    return newToken != null;
  }

  // ── FORGOT PASSWORD (offline) ─────────────────────────────
  Future<Map<String, dynamic>?> sendResetCode(String input) async {
    try {
      return await ref.read(sendResetCodeUseCaseProvider).call(input);
    } catch (_) {
      return null;
    }
  }

  Future<bool> verifyResetCode(String userId, String code) =>
      ref.read(verifyResetCodeUseCaseProvider).call(userId, code);

  Future<void> resetPassword(String userId, String newPassword) async {
    await ref.read(resetPasswordUseCaseProvider).call(
      ResetPasswordParams(userId: userId, newPassword: newPassword),
    );
  }

  // ── Getters ───────────────────────────────────────────────
  UserEntity? get currentUser   => state.user;
  int?        get currentUserId => state.user?.id;

  // ── Refresh current user (used by PendingApprovalScreen) ─
  Future<void> refreshCurrentUser(BuildContext context) async {
    try {
      final user = await ref.read(authRepositoryProvider).getCurrentUser();
      if (user == null) return;
      state = AuthState.authenticated(user);
      if (user.isApproved && context.mounted) {
        // ignore: use_build_context_synchronously
        Navigator.of(context).pushNamedAndRemoveUntil('/dashboard', (_) => false);
      }
    } catch (_) {}
  }
}

