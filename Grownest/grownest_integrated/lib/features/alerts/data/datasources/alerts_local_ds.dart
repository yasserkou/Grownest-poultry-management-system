import 'package:flutter/foundation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../shared/services/auth_service.dart';
import '../../../../shared/services/local_storage_service.dart';

/// Pure storage layer — لا business logic هنا.
/// المسؤوليات الوحيدة: تحميل من SharedPreferences، حفظ، إدخال، حذف.
/// Duplicate check، normalization، reason logic → AlertsRepository أو UseCase
class AlertsLocalDataSource {
  final AuthService         _authService;
  final LocalStorageService _storage;

  AlertsLocalDataSource(this._authService, this._storage);

  final List<Map<String, dynamic>> _alerts = [];

  /// قائمة غير قابلة للتعديل — دائماً نسخة جديدة
  List<Map<String, dynamic>> get alerts =>
      List.unmodifiable(_alerts);

  bool    _isLoaded      = false;
  String? _currentUserId;

  // ── LOAD ────────────────────────────────────────────────────
  Future<void> loadAlerts() async {
    try {
      final userId = _authService.getCurrentUserId();
      if (userId == null) { _alerts.clear(); return; }

      if (_currentUserId != userId) {
        _currentUserId = userId;
        _isLoaded      = false;
        _alerts.clear();
      }
      if (_isLoaded) return;

      final data = _storage.getList(StorageKeys.alerts(userId));
      _alerts
        ..clear()
        ..addAll(data!);
      _isLoaded = true;
    } catch (e) {
      debugPrint('AlertsLocalDataSource.loadAlerts error: $e');
      _alerts.clear();
      _isLoaded = true;
    }
  }

  // ── SAVE ────────────────────────────────────────────────────
  Future<void> saveAlerts() async {
    final userId = _authService.getCurrentUserId();
    if (userId == null) return;
    await _storage.setList(StorageKeys.alerts(userId), _alerts);
  }

  // ── INSERT — يُدخل Map جاهزاً من Repository ─────────────────
  // لا logic هنا — فقط insert + save
  Future<Map<String, dynamic>> insertAlert(
    Map<String, dynamic> alertMap,
  ) async {
    await loadAlerts();
    final copy = Map<String, dynamic>.from(alertMap);
    _alerts.insert(0, copy);
    await saveAlerts();
    return Map<String, dynamic>.from(copy); // نسخة محمية للـ caller
  }

  // ── REMOVE ──────────────────────────────────────────────────
  Future<void> removeAt(int index) async {
    await loadAlerts();
    if (index < 0 || index >= _alerts.length) return;
    _alerts.removeAt(index);
    await saveAlerts();
  }

  // ── RESET ───────────────────────────────────────────────────
  void resetForNewUser() {
    _isLoaded      = false;
    _currentUserId = null;
    _alerts.clear();
  }

  Future<void> replaceAll(List<Map<String, dynamic>> items) async {
    _currentUserId ??= _authService.getCurrentUserId() ?? 'guest';
    _alerts
      ..clear()
      ..addAll(items.map((a) => Map<String, dynamic>.from(a)));
    _isLoaded = true;
    await saveAlerts();
  }
}
