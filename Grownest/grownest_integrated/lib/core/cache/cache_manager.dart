import '../../shared/services/local_storage_service.dart';
import 'cache_policy.dart';

class CacheManager {
  final LocalStorageService _storage;

  CacheManager(this._storage);

  /// Returns cached list or null if expired / missing
  List<Map<String, dynamic>>? getList(String key, CachePolicy policy) {
    final timestampKey = '${key}_ts';
    final tsStr = _storage.getString(timestampKey);
    final lastFetched = tsStr != null ? DateTime.tryParse(tsStr) : null;

    if (policy.isExpired(lastFetched)) return null;
    return _storage.getList(key);
  }

  Future<void> setList(String key, List<Map<String, dynamic>> data) async {
    await _storage.setList(key, data);
    await _storage.setString('${key}_ts', DateTime.now().toIso8601String());
  }

  Future<void> invalidate(String key) async {
    await _storage.remove(key);
    await _storage.remove('${key}_ts');
  }
}
