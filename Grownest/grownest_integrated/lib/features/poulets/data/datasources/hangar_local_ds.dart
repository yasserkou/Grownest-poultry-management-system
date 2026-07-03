import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../shared/services/auth_service.dart';
import '../../../../shared/services/local_storage_service.dart';

class HangarLocalDataSource {
  final AuthService         _auth;
  final LocalStorageService _storage;

  HangarLocalDataSource(this._auth, this._storage);

  final List<Map<String, dynamic>> _hangars = [];
  List<Map<String, dynamic>> get hangars =>
      _hangars.map((e) => Map<String, dynamic>.from(e)).toList();

  bool    _isLoaded    = false;
  String? _lastUserId;

  String _key(String uid) => StorageKeys.hangars(uid);

  Future<void> load() async {
    final uid = _auth.getCurrentUserId() ?? 'guest';
    if (_lastUserId != uid) {
      _lastUserId = uid;
      _isLoaded   = false;
      _hangars.clear();
    }
    if (_isLoaded) return;
    try {
      final raw = _storage.getString(_key(uid));
      _hangars.clear();
      if (raw != null && raw.isNotEmpty) {
        final List decoded = jsonDecode(raw);
        _hangars.addAll(decoded.map((e) {
          final h = Map<String, dynamic>.from(e);
          h['isFull']   ??= false;
          h['capacite'] ??= 0;
          return h;
        }));
      }
      _isLoaded = true;
    } catch (e) {
      debugPrint('HangarDs.load error: $e');
      _isLoaded = true;
    }
  }

  Future<void> _save() async {
    final uid = _lastUserId ?? _auth.getCurrentUserId() ?? 'guest';
    try {
      await _storage.setString(_key(uid), jsonEncode(_hangars));
    } catch (e) {
      debugPrint('HangarDs.save error: $e');
    }
  }

  Future<Map<String, dynamic>> addHangar(String nom, int capacite) async {
    await load();
    final newH = {
      'id':       DateTime.now().millisecondsSinceEpoch.toString(),
      'nom':      nom.trim(),
      'capacite': capacite,
      'isFull':   false,
    };
    _hangars.add(newH);
    await _save();
    return Map<String, dynamic>.from(newH);
  }

  Future<void> removeHangar(String id) async {
    await load();
    _hangars.removeWhere((h) => h['id'] == id);
    await _save();
  }

  Future<void> renameHangar(String id, String newNom) async {
    await load();
    final idx = _hangars.indexWhere((h) => h['id'] == id);
    if (idx >= 0) {
      _hangars[idx] = {..._hangars[idx], 'nom': newNom.trim()};
      await _save();
    }
  }

  Future<void> markFull(String id) async {
    await load();
    final idx = _hangars.indexWhere((h) => h['id'] == id);
    if (idx >= 0) {
      _hangars[idx] = {..._hangars[idx], 'isFull': true};
      await _save();
    }
  }

  Future<void> clearHangar(String id) async {
    await load();
    final idx = _hangars.indexWhere((h) => h['id'] == id);
    if (idx >= 0) {
      _hangars[idx] = {..._hangars[idx], 'isFull': false};
      await _save();
    }
  }

  bool isHangarFull(String id) {
    final h = _hangars.firstWhere(
      (h) => h['id'] == id,
      orElse: () => {'isFull': false},
    );
    return h['isFull'] == true;
  }

  void resetForNewUser() {
    _isLoaded   = false;
    _lastUserId = null;
    _hangars.clear();
  }

  Future<void> saveHangar(Map<String, dynamic> hangar) async {
    await load();
    final id  = hangar['id']?.toString() ?? '';
    final idx = _hangars.indexWhere((h) => h['id'] == id);
    if (idx >= 0) {
      _hangars[idx] = Map<String, dynamic>.from(hangar);
    } else {
      _hangars.add(Map<String, dynamic>.from(hangar));
    }
    await _save();
  }

  Future<void> replaceAll(List<Map<String, dynamic>> hangars) async {
    _hangars
      ..clear()
      ..addAll(hangars.map((h) => Map<String, dynamic>.from(h)));
    _isLoaded = true;
    await _save();
  }
}
