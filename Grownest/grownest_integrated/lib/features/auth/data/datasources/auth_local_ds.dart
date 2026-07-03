import '../../../../shared/services/auth_service.dart';

/// يتعامل مع SharedPreferences مباشرة عبر AuthService
class AuthLocalDataSource {
  final AuthService _authService;
  const AuthLocalDataSource(this._authService);

  Future<Map<String, dynamic>?> login(String input, String password) =>
      _authService.login(input, password);

  Future<bool> register(Map<String, dynamic> userData) =>
      _authService.registerUser(userData);

  Future<void> logout() => _authService.logout();

  Map<String, dynamic>? getCurrentUser() => _authService.getCurrentUser();

  Future<void> updateUser(Map<String, dynamic> updatedUser) =>
      _authService.updateUser(updatedUser);

  bool isLoggedIn() => _authService.isLoggedIn();

  /// يُرسل كود إعادة التعيين — يُرجع null إذا لم يوجد حساب
  Future<Map<String, dynamic>?> sendResetCode(String input) =>
      _authService.sendResetCode(input);

  /// يُعيد تعيين كلمة المرور
  Future<void> resetPassword(String userId, String newPassword) =>
      _authService.resetPassword(userId, newPassword);
}
