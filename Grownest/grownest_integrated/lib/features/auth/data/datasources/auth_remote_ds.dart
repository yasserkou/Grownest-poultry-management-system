import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../shared/services/token_service.dart';

/// ─────────────────────────────────────────────────────────────
/// AuthRemoteDataSource — يتعامل مع Djoser + SimpleJWT endpoints
/// ─────────────────────────────────────────────────────────────
class AuthRemoteDataSource {
  final ApiClient    _api;
  final TokenService _tokenService;

  const AuthRemoteDataSource({
    required ApiClient    apiClient,
    required TokenService tokenService,
  })  : _api          = apiClient,
        _tokenService = tokenService;

  // ── REGISTER ─────────────────────────────────────────────
  /// POST /api/auth/users/
  /// Body: { email, password, re_password, role, name?, phone? }
  /// Response: { id, email, ... }
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String rePassword,
    required String role,       // "eleveur" | "client"
    String? name,
    String? phone,
  }) async {
    final body = <String, dynamic>{
      'email':       email,
      'password':    password,
      're_password': rePassword,
      'role':        role,
    };
    if (name  != null && name.isNotEmpty)  body['name']  = name;
    if (phone != null && phone.isNotEmpty) body['phone'] = phone;

    final data = await _api.post(
      ApiConstants.register,
      body:     body,
      withAuth: false,
    );
    return Map<String, dynamic>.from(data as Map);
  }

  // ── LOGIN ─────────────────────────────────────────────────
  /// POST /api/auth/jwt/create/
  /// Body: { email, password }
  /// Response: { access, refresh }
  Future<Map<String, String>> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post(
      ApiConstants.login,
      body:     {'email': email, 'password': password},
      withAuth: false,
    );
    final map = Map<String, dynamic>.from(data as Map);
    final access  = map['access']?.toString()  ?? '';
    final refresh = map['refresh']?.toString() ?? '';

    // حفظ tokens فوراً
    await _tokenService.saveTokens(access: access, refresh: refresh);

    return {'access': access, 'refresh': refresh};
  }

  // ── REFRESH TOKEN ─────────────────────────────────────────
  /// POST /api/auth/jwt/refresh/
  /// Body: { refresh }
  /// Response: { access } (و refresh جديد لأن ROTATE_REFRESH_TOKENS=True)
  Future<String?> refreshAccessToken() async {
    final refresh = await _tokenService.getRefreshToken();
    if (refresh == null) return null;

    try {
      final data = await _api.post(
        ApiConstants.refreshToken,
        body:     {'refresh': refresh},
        withAuth: false,
      );
      final map     = Map<String, dynamic>.from(data as Map);
      final access  = map['access']?.toString()  ?? '';
      final newRefresh = map['refresh']?.toString();  // قد يكون موجوداً مع ROTATE=True

      if (newRefresh != null) {
        await _tokenService.saveTokens(access: access, refresh: newRefresh);
      } else {
        await _tokenService.saveAccessToken(access);
      }
      return access;
    } catch (_) {
      await _tokenService.clearTokens();
      return null;
    }
  }

  // ── GET CURRENT USER ──────────────────────────────────────
  /// GET /api/accounts/me/
  /// Response: { success: true, data: { id, email, ... } }
  Future<Map<String, dynamic>> getCurrentUser() async {
    final data = await _api.get(ApiConstants.me);
    return Map<String, dynamic>.from(data as Map);
  }

  // ── UPDATE PROFILE ────────────────────────────────────────
  /// PATCH /api/accounts/me/
  Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> updates) async {
    final data = await _api.patch(ApiConstants.me, body: updates);
    return Map<String, dynamic>.from(data as Map);
  }

  // ── LOGOUT ────────────────────────────────────────────────
  /// حذف tokens محلياً (لا endpoint محدد لـ JWT logout في الإعداد الحالي)
  Future<void> logout() async {
    await _tokenService.clearTokens();
  }

  // ── SETTINGS ─────────────────────────────────────────────
  /// GET /api/accounts/me/settings/
  Future<Map<String, dynamic>> getSettings() async {
    final data = await _api.get(ApiConstants.meSettings);
    return Map<String, dynamic>.from(data as Map);
  }

  /// PATCH /api/accounts/me/settings/
  Future<Map<String, dynamic>> updateSettings(Map<String, dynamic> updates) async {
    final data = await _api.patch(ApiConstants.meSettings, body: updates);
    return Map<String, dynamic>.from(data as Map);
  }
}
