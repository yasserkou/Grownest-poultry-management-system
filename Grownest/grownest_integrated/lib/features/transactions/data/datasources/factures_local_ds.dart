import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../shared/services/auth_service.dart';
import '../../../../shared/services/local_storage_service.dart';

/// Pure storage layer — لا Finance coupling هنا.
/// كل عملية تُرجع الأرقام المالية المتأثرة
/// حتى يتمكن Repository من تحديث Finance.
class FacturesLocalDataSource {
  final AuthService         _authService;
  final LocalStorageService _storage;

  // ✅ حُذف: FinanceLocalDataSource — لا coupling بين DS
  FacturesLocalDataSource(this._authService, this._storage);

  List<Map<String, dynamic>> _factures = [
    {'type': 'Eau',          'history': [], 'historyStack': []},
    {'type': 'Gaz',          'history': [], 'historyStack': []},
    {'type': 'Électricité',  'history': [], 'historyStack': []},
  ];

  List<Map<String, dynamic>> get factures => _factures;

  String? _lastUserId;
  bool    _isLoaded  = false;
  bool    _isSyncing = false;

  String _getKey(String userId) => StorageKeys.factures(userId);

  // ── LOAD ────────────────────────────────────────────────────
  Future<void> loadFactures() async {
    final userId = _authService.getCurrentUserId() ?? 'guest';
    if (_lastUserId != userId) {
      _lastUserId = userId;
      _isLoaded   = false;
    }
    if (_isLoaded) return;
    try {
      final data = _storage.getString(_getKey(userId));
      if (data != null && data.isNotEmpty) {
        final List decoded = jsonDecode(data);
        _factures = decoded.map<Map<String, dynamic>>((e) {
          final map = Map<String, dynamic>.from(e);
          map['history']      ??= [];
          map['historyStack'] ??= [];
          return map;
        }).toList();
      } else {
        _factures = [
          {'type': 'Eau',         'history': [], 'historyStack': []},
          {'type': 'Gaz',         'history': [], 'historyStack': []},
          {'type': 'Électricité', 'history': [], 'historyStack': []},
        ];
      }
      _isLoaded = true;
    } catch (e) {
      debugPrint('loadFactures error: $e');
    }
  }

  // ── SAVE ────────────────────────────────────────────────────
  Future<void> _save() async {
    try {
      final userId = _authService.getCurrentUserId() ?? 'guest';
      await _storage.setString(_getKey(userId), jsonEncode(_factures));
    } catch (e) {
      debugPrint('saveFactures error: $e');
    }
  }

  // ── SYNC USER ────────────────────────────────────────────────
  Future<void> syncUser() async {
    if (_isSyncing) return;
    _isSyncing = true;
    try {
      final currentUser = _authService.getCurrentUserId() ?? 'guest';
      if (_lastUserId != currentUser) {
        _lastUserId = currentUser;
        _isLoaded   = false;
        await loadFactures();
      }
    } finally {
      _isSyncing = false;
    }
  }

  // ── ADD FACTURE — يُرجع المبلغ المضاف (للـ Repository) ──────
  Future<double> addFacture(int index, double montant) async {
    if (index < 0 || index >= _factures.length) return 0;
    final facture = _factures[index];
    facture['history']      ??= [];
    facture['historyStack'] ??= [];

    (facture['historyStack'] as List).add(
      List<Map<String, dynamic>>.from(
        (facture['history'] as List).map((e) => Map<String, dynamic>.from(e)),
      ),
    );
    (facture['history'] as List).add({
      'date':    DateTime.now().toIso8601String(),
      'montant': montant,
    });

    await _save();
    return montant; // ✅ يُرجع المبلغ — Repository يتكفل بـ Finance
  }

  // ── UNDO FACTURE — يُرجع المبلغ المُلغى ─────────────────────
  Future<double> undoFacture(int index) async {
    if (index < 0 || index >= _factures.length) return 0;
    final facture = _factures[index];
    facture['history']      ??= [];
    facture['historyStack'] ??= [];

    final stack = facture['historyStack'] as List;
    if (stack.isEmpty) return 0;

    double lastAmount = 0;
    final hist = facture['history'] as List;
    if (hist.isNotEmpty) {
      lastAmount = (hist.last['montant'] as num).toDouble();
    }
    facture['history'] =
        List<Map<String, dynamic>>.from(stack.removeLast());

    await _save();
    return lastAmount; // ✅ يُرجع المبلغ — Repository يتكفل بـ Finance
  }

  // ── RESET FACTURE — يُرجع المجموع المُعاد ───────────────────
  Future<double> resetFacture(int index) async {
    if (index < 0 || index >= _factures.length) return 0;
    final facture = _factures[index];

    double total = 0;
    for (final h in List.from(facture['history'] as List? ?? [])) {
      total += (h['montant'] as num).toDouble();
    }

    (facture['history']      as List).clear();
    (facture['historyStack'] as List).clear();

    await _save();
    return total; // ✅ يُرجع المجموع — Repository يتكفل بـ Finance
  }

  // ── Remote sync helpers ────────────────────────────────────
  Future<void> replaceAll(List<Map<String, dynamic>> items) async {
    if (!_isLoaded) await loadFactures();
    for (int i = 0; i < items.length && i < _factures.length; i++) {
      _factures[i]
        ..['history']      = items[i]['history'] ?? _factures[i]['history']
        ..['historyStack'] = items[i]['history_stack'] ?? _factures[i]['historyStack'] ?? [];
    }
    await _save();
  }

  Future<void> updateFromBackend(int index, Map<String, dynamic> res) async {
    if (!_isLoaded) await loadFactures();
    if (index < 0 || index >= _factures.length) return;
    final history = res['history'];
    if (history is List) {
      _factures[index]['history'] = history
          .map((h) => Map<String, dynamic>.from(h as Map))
          .toList();
    }
    await _save();
  }
}
