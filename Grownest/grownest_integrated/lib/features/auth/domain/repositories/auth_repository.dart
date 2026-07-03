import '../entities/user.dart';

abstract class AuthRepository {
  /// تسجيل الدخول عبر Backend — يُرجع UserEntity أو null عند الخطأ
  Future<UserEntity?> login(String email, String password);

  /// تسجيل حساب جديد
  /// userData: { email, password, re_password, role, name?, phone? }
  Future<bool> register(Map<String, dynamic> userData);

  /// تسجيل الخروج (مسح tokens)
  Future<void> logout();

  /// جلب بيانات المستخدم الحالي من الـ cache أو الـ API
  Future<UserEntity?> getCurrentUser();

  /// تحديث الـ profile عبر API
  Future<UserEntity?> updateUser(Map<String, dynamic> updates);

  /// هل المستخدم مسجل دخول (token موجود)
  Future<bool> isLoggedIn();

  /// تجديد الـ access token
  Future<String?> refreshToken();

  /// إرسال كود إعادة تعيين كلمة المرور (offline fallback)
  Future<Map<String, dynamic>?> sendResetCode(String input);

  /// إعادة تعيين كلمة المرور (offline)
  Future<void> resetPassword(String userId, String newPassword);
}
