import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../shared/services/auth_service.dart';
import '../../../../shared/services/local_storage_service.dart';

class PouletLocalDataSource {
  final AuthService _authService;
  final LocalStorageService _storage;

  PouletLocalDataSource(this._authService, this._storage);

  final List<Map<String, dynamic>> _lots = [];
  List<Map<String, dynamic>> get lots =>
      _lots.map((e) => Map<String, dynamic>.from(e)).toList();

  bool _isLoaded = false;
  String? _lastUserId;

  String _getKey(String userId) => StorageKeys.poulets(userId);

  Future<void> loadLots() async {
    final uid = _authService.getCurrentUserId() ?? 'guest';
    if (_lastUserId != uid) {
      _isLoaded = false;
      _lastUserId = uid;
      _lots.clear();
    }
    if (_isLoaded) return;
    try {
      final data = _storage.getString(_getKey(uid));
      _lots.clear();
      if (data != null && data.isNotEmpty) {
        final List decoded = jsonDecode(data);
        _lots.addAll(decoded.map((e) => Map<String, dynamic>.from(e)));
      }
      _isLoaded = true;
    } catch (e) {
      debugPrint('loadLots error: $e');
      _lots.clear();
      _isLoaded = true;
    }
  }

  Future<void> saveLots() async {
    final uid = _authService.getCurrentUserId() ?? 'guest';
    try {
      await _storage.setString(_getKey(uid), jsonEncode(_lots));
    } catch (e) {
      debugPrint('saveLots error: $e');
    }
  }

  Future<void> addLot(Map<String, dynamic> lot) async {
    if (lot.isEmpty) return;
    await loadLots();
    _lots.add(Map<String, dynamic>.from(lot));
    await saveLots();
  }

  Future<void> removeLot(int index) async {
    await loadLots();
    if (index < 0 || index >= _lots.length) return;
    _lots.removeAt(index);
    await saveLots();
  }

  /// ✅ Supprime le lot lié à un hangar — appelé après vente complète
  Future<void> removeLotByHangarId(String hangarId) async {
    await loadLots();
    _lots.removeWhere((l) => l['hangarId'] == hangarId);
    await saveLots();
  }

  /// Vérifie si un hangar a déjà un lot
  bool hangarHasLot(String hangarId) {
    return _lots.any((l) => l['hangarId'] == hangarId);
  }

  Future<void> updateLotAt(int index, Map<String, dynamic> lot) async {
    await loadLots();
    if (index < 0 || index >= _lots.length) return;
    _lots[index] = Map<String, dynamic>.from(lot);
    await saveLots();
  }

  Future<void> updateLotByNom(Map<String, dynamic> updatedLot) async {
    await loadLots();
    final nom = updatedLot['nom'];
    final idx = _lots.indexWhere((l) => l['nom'] == nom);
    if (idx >= 0) {
      _lots[idx] = Map<String, dynamic>.from(updatedLot);
      await saveLots();
    }
  }

  void resetForNewUser() {
    _isLoaded = false;
    _lastUserId = null;
    _lots.clear();
  }

  // ── Methods added for remote-first sync ─────────────────

  /// Sauvegarde / met à jour un lot venant du backend (avec backendId)
  Future<void> saveLot(Map<String, dynamic> lot) async {
    await loadLots();
    final id = lot['id']?.toString() ?? '';
    final idx = _lots.indexWhere((l) => l['id']?.toString() == id);
    if (idx >= 0) {
      _lots[idx] = Map<String, dynamic>.from(lot);
    } else {
      _lots.add(Map<String, dynamic>.from(lot));
    }
    await saveLots();
  }

  /// Remplace tout le cache local par les données du backend
  Future<void> replaceAll(List<Map<String, dynamic>> lots) async {
    _lots
      ..clear()
      ..addAll(lots.map((l) => Map<String, dynamic>.from(l)));
    _isLoaded = true;
    await saveLots();
  }
}
