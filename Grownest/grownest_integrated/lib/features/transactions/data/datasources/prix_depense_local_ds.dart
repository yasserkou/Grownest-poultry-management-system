import 'package:flutter/foundation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../shared/services/auth_service.dart';
import '../../../../shared/services/local_storage_service.dart';

/// Datasource for purchase items (alimentation prices, poulet prices, etc.)
/// Lives in transactions because it feeds the financial summary.
class PrixDeposiLocalDataSource {
  final AuthService _auth;
  final LocalStorageService _storage;

  PrixDeposiLocalDataSource(this._auth, this._storage);

  final List<Map<String, dynamic>> _items = [];
  List<Map<String, dynamic>> get items => List.unmodifiable(_items);

  bool _isLoaded = false;
  String? _lastUserId;

  String _getKey(String uid) => StorageKeys.prixDeposi(uid);
  String get _uid => _auth.getCurrentUserId() ?? 'guest';

  // ─── Load ────────────────────────────────────────────────
  Future<void> loadItems() async {
    final uid = _uid;
    if (_lastUserId != uid) {
      _lastUserId = uid;
      _isLoaded = false;
      _items.clear();
    }
    if (_isLoaded) return;
    try {
      final data = _storage.getList(_getKey(uid));
      _items
        ..clear()
        ..addAll(data!);
      _isLoaded = true;
    } catch (e) {
      debugPrint('loadItems error: $e');
      _isLoaded = true;
    }
  }

  // ─── Save ────────────────────────────────────────────────
  Future<void> saveItems() async {
    try {
      await _storage.setList(_getKey(_uid), _items);
    } catch (e) {
      debugPrint('saveItems error: $e');
    }
  }

  // ─── Add single item ─────────────────────────────────────
  Future<void> addItem(Map<String, dynamic> item) async {
    await loadItems();
    _items.insert(0, {
      ...Map<String, dynamic>.from(item),
      'date': item['date'] is DateTime
          ? (item['date'] as DateTime).toIso8601String()
          : item['date']?.toString() ?? DateTime.now().toIso8601String(),
    });
    await saveItems();
  }

  /// Add item without saving (batch mode — call saveItems() after)
  void addItems(Map<String, dynamic> item) {
    _items.insert(0, {
      ...Map<String, dynamic>.from(item),
      'date': item['date'] is DateTime
          ? (item['date'] as DateTime).toIso8601String()
          : item['date']?.toString() ?? DateTime.now().toIso8601String(),
    });
  }

  Future<void> removeItem(int index) async {
    await loadItems();
    if (index < 0 || index >= _items.length) return;
    _items.removeAt(index);
    await saveItems();
  }

  Future<void> updateItem(int index, Map<String, dynamic> item) async {
    await loadItems();
    if (index < 0 || index >= _items.length) return;
    _items[index] = Map<String, dynamic>.from(item);
    await saveItems();
  }

  void resetForNewUser() {
    _isLoaded = false;
    _lastUserId = null;
    _items.clear();
  }
}
