import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// ─────────────────────────────────────────────────────────────
/// LocalStorageService — SharedPreferences wrapper
/// Provides typed read/write helpers used by all local data sources.
/// ─────────────────────────────────────────────────────────────
class LocalStorageService {
  final SharedPreferences _prefs;
  const LocalStorageService(this._prefs);

  // ── String ──────────────────────────────────────────────────
  String? getString(String key) => _prefs.getString(key);

  Future<bool> setString(String key, String value) =>
      _prefs.setString(key, value);

  // ── List<Map> — stored as JSON string ───────────────────────
  List<Map<String, dynamic>>? getList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (_) {}
    return null;
  }

  Future<bool> setList(String key, List<Map<String, dynamic>> data) {
    return _prefs.setString(key, jsonEncode(data));
  }

  // ── Map ─────────────────────────────────────────────────────
  Map<String, dynamic>? getMap(String key) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {}
    return null;
  }

  Future<bool> setMap(String key, Map<String, dynamic> data) =>
      _prefs.setString(key, jsonEncode(data));

  // ── Bool ────────────────────────────────────────────────────
  bool? getBool(String key) => _prefs.getBool(key);
  Future<bool> setBool(String key, bool value) => _prefs.setBool(key, value);

  // ── Remove ──────────────────────────────────────────────────
  Future<bool> remove(String key) => _prefs.remove(key);

  // ── Contains ────────────────────────────────────────────────
  bool containsKey(String key) => _prefs.containsKey(key);
}
