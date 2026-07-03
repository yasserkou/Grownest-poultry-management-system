import '../../../../shared/services/auth_service.dart';
import '../../../../shared/services/local_storage_service.dart';

/// يحفظ بطاقة الدفع في local storage
/// AlimentationNotifier يستدعيه بدل الوصول المباشر للـ storage
class SaveDepenseUseCase {
  final AuthService         _auth;
  final LocalStorageService _storage;
  const SaveDepenseUseCase(this._auth, this._storage);

  Future<void> call(Map<String, dynamic> card) async {
    final uid  = _auth.getCurrentUserId() ?? 'guest';
    final key  = 'depenses_$uid';
    final list = _storage.getList(key)!..add(card);
    await _storage.setList(key, list);
  }
}
