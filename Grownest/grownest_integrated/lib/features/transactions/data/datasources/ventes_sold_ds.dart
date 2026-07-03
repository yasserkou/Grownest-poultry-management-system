import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../shared/services/local_storage_service.dart';

/// Datasource for sold lots persistence.
/// Moved from _VenteStorage (was inside ventes_screen.dart) → proper data layer.
class VentesSoldLocalDataSource {
  final LocalStorageService _storage;
  final String userId;

  VentesSoldLocalDataSource(this._storage, this.userId);

  String _lotKey(String nom)   => 'vente_${userId}_$nom';
  String get _soldListKey       => 'sold_lots_$userId';

  final Map<String, Map<String, dynamic>> _cache = {};

  // ── Save per-lot sale progress ────────────────────────────
  Future<void> saveLotProgress(String nom, Map<String, dynamic> data) async {
    _cache[nom] = Map<String, dynamic>.from(data);
    try {
      await _storage.setString(_lotKey(nom), jsonEncode(_cache[nom]));
    } catch (e) {
      debugPrint('saveLotProgress error: $e');
    }
  }

  // ── Get per-lot sale progress ─────────────────────────────
  Future<Map<String, dynamic>?> getLotProgress(String nom) async {
    try {
      final saved = _storage.getString(_lotKey(nom));
      if (saved != null && saved.isNotEmpty) {
        final decoded = jsonDecode(saved);
        if (decoded is Map<String, dynamic>) {
          _cache[nom] = decoded;
          return decoded;
        }
      }
    } catch (e) {
      debugPrint('getLotProgress error: $e');
    }
    return null;
  }

  // ── Get all sold lots ─────────────────────────────────────
  Future<List<Map<String, dynamic>>> getSoldLots() async {
    try {
      final raw = _storage.getString(_soldListKey);
      if (raw != null && raw.isNotEmpty) {
        final List decoded = jsonDecode(raw);
        return decoded
            .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
            .toList();
      }
    } catch (e) {
      debugPrint('getSoldLots error: $e');
    }
    return [];
  }

  // ── Add a sold lot snapshot ───────────────────────────────
  Future<void> addSoldLot(Map<String, dynamic> lotSnapshot) async {
    try {
      final list = await getSoldLots();
      if (!list.any((l) => l['nom'] == lotSnapshot['nom'])) {
        list.add(lotSnapshot);
        await _storage.setString(_soldListKey, jsonEncode(list));
      }
    } catch (e) {
      debugPrint('addSoldLot error: $e');
    }
  }

  // ── Remove a sold lot ─────────────────────────────────────
  Future<void> removeSoldLot(String nom) async {
    try {
      final list = await getSoldLots();
      list.removeWhere((l) => l['nom'] == nom);
      await _storage.setString(_soldListKey, jsonEncode(list));
    } catch (e) {
      debugPrint('removeSoldLot error: $e');
    }
  }
}
