import 'package:flutter/foundation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../shared/services/auth_service.dart';
import '../../../../shared/services/local_storage_service.dart';

class VentesLocalDataSource {
  final AuthService _authService;
  final LocalStorageService _storage;

  VentesLocalDataSource(this._authService, this._storage);

  final List<Map<String, dynamic>> _ventes = [];
  List<Map<String, dynamic>> get ventes => List.unmodifiable(_ventes);

  bool _isLoaded = false;
  String? _currentUserId;

  String _getUserId() => _authService.getCurrentUserId() ?? 'guest';
  String _getKey() => StorageKeys.ventes(_currentUserId ?? 'guest');

  Future<void> loadVentes() async {
    final userId = _getUserId();
    if (_currentUserId != userId) {
      _currentUserId = userId;
      _isLoaded = false;
      _ventes.clear();
    }
    if (_isLoaded) return;
    try {
      final data = _storage.getList(_getKey());
      _ventes
        ..clear()
        ..addAll(data!);
      _isLoaded = true;
    } catch (e) {
      debugPrint('loadVentes error: $e');
      _ventes.clear();
      _isLoaded = true;
    }
  }

  Future<void> _save() async {
    await _storage.setList(_getKey(), _ventes);
  }

  Future<void> addVente(Map<String, dynamic> vente) async {
    if (!_isLoaded) await loadVentes();
    _ventes.insert(0, {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      ...vente,
      'date': DateTime.now().toIso8601String(),
    });
    await _save();
  }

  Future<void> removeVente(int index) async {
    if (!_isLoaded) await loadVentes();
    if (index < 0 || index >= _ventes.length) return;
    _ventes.removeAt(index);
    await _save();
  }

  Future<void> resetForUser() async {
    _isLoaded = false;
    _currentUserId = _getUserId();
    _ventes.clear();
    await _save();
  }

  Future<void> replaceAll(List<Map<String, dynamic>> items) async {
    _currentUserId ??= _getUserId();
    _ventes
      ..clear()
      ..addAll(items.map((v) => Map<String, dynamic>.from(v)));
    _isLoaded = true;
    await _save();
  }
}
