import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../shared/services/auth_service.dart';
import '../../../../shared/services/local_storage_service.dart';

/// Datasource for manual depenses (prix_depenses_screen) and auto-generated
/// depense cards (alimentation, poulet purchase).
/// Centralises all JSON parsing that was scattered across screens.
class DepensesLocalDataSource {
  final AuthService         _auth;
  final LocalStorageService _storage;

  DepensesLocalDataSource(this._auth, this._storage);

  String get _key => 'depenses_${_auth.getCurrentUserId() ?? "guest"}';

  // ── Load all depenses ─────────────────────────────────────
  List<Map<String, dynamic>> loadAll() {
    try {
      final raw = _storage.getString(_key);
      if (raw == null || raw.isEmpty) return [];
      final List decoded = jsonDecode(raw);
      return decoded
          .map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (e) {
      debugPrint('DepensesLocalDataSource.loadAll error: $e');
      return [];
    }
  }

  // ── Save all depenses ─────────────────────────────────────
  Future<void> saveAll(List<Map<String, dynamic>> depenses) async {
    try {
      await _storage.setString(_key, jsonEncode(depenses));
    } catch (e) {
      debugPrint('DepensesLocalDataSource.saveAll error: $e');
    }
  }

  // ── Add a single depense card ─────────────────────────────
  Future<void> addDepense(Map<String, dynamic> card) async {
    final list = loadAll();
    list.insert(0, {
      ...card,
      'date': card['date'] is DateTime
          ? (card['date'] as DateTime).toIso8601String()
          : card['date']?.toString() ?? DateTime.now().toIso8601String(),
    });
    await saveAll(list);
  }

  // ── Delete depenses at indexes ────────────────────────────
  Future<void> deleteAtIndexes(List<int> indexes) async {
    final list = loadAll();
    final sorted = [...indexes]..sort((b, a) => a.compareTo(b));
    for (final i in sorted) {
      if (i >= 0 && i < list.length) list.removeAt(i);
    }
    await saveAll(list);
  }

  // ── Compute manual depenses total (excludes Poulets + Alimentation) ──
  double computeManualTotal() {
    final list = loadAll();
    return list.fold(0.0, (sum, item) {
      final type = item['type']?.toString() ?? '';
      if (type == 'Poulets' || type == 'Alimentation') return sum;
      final price = item['price'];
      return sum + (price is num ? price.toDouble() : 0.0);
    });
  }
}
