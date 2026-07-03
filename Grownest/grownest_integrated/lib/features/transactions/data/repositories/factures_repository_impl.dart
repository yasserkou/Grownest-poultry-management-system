import 'package:flutter/foundation.dart';
import '../../domain/repositories/factures_repository.dart';
import '../datasources/factures_local_ds.dart';
import '../datasources/factures_remote_ds.dart';

/// ─────────────────────────────────────────────────────────────
/// FacturesRepositoryImpl — Remote-first
/// Backend pk = type string: 'Eau' | 'Gaz' | 'Electricite'
/// ─────────────────────────────────────────────────────────────
class FacturesRepositoryImpl implements FacturesRepository {
  final FacturesLocalDataSource  _local;
  final FacturesRemoteDataSource _remote;

  const FacturesRepositoryImpl(this._local, this._remote);

  // ── GET ──────────────────────────────────────────────────────
  @override
  Future<List<Map<String, dynamic>>> getFactures() async {
    try {
      final list = await _remote.getFactures();
      // Cache locally for offline fallback
      await _local.replaceAll(list);
      return list;
    } catch (e) {
      debugPrint('FacturesRepo.getFactures remote failed, using local: $e');
      await _local.loadFactures();
      return _local.factures;
    }
  }

  // ── ADD ENTRY ────────────────────────────────────────────────
  /// [index] = 0-based index into local list (0=Eau, 1=Gaz, 2=Electricite)
  @override
  Future<double> addFacture(int index, double montant) async {
    final type = _typeForIndex(index);
    try {
      final date = DateTime.now().toString().substring(0, 10);
      final res  = await _remote.addEntry(type, montant, date: date);
      // Update local cache from backend response
      await _local.updateFromBackend(index, res);
      return montant;
    } catch (e) {
      debugPrint('FacturesRepo.addEntry remote failed, writing locally: $e');
      return _local.addFacture(index, montant);
    }
  }

  // ── UNDO ENTRY ───────────────────────────────────────────────
  @override
  Future<double> undoFacture(int index) async {
    final type = _typeForIndex(index);
    try {
      final res = await _remote.undoEntry(type);
      await _local.updateFromBackend(index, res);
      // Return undone amount from backend (last entry amount)
      return _d(res['last_undone_amount'] ?? res['last_entry_amount'] ?? 0);
    } catch (e) {
      debugPrint('FacturesRepo.undoEntry remote failed, writing locally: $e');
      return _local.undoFacture(index);
    }
  }

  // ── RESET ─────────────────────────────────────────────────────
  @override
  Future<double> resetFacture(int index) async {
    final type = _typeForIndex(index);
    try {
      final res   = await _remote.resetFacture(type);
      final total = _d(res['total_cleared'] ?? 0);
      await _local.updateFromBackend(index, res);
      return total;
    } catch (e) {
      debugPrint('FacturesRepo.resetFacture remote failed, writing locally: $e');
      return _local.resetFacture(index);
    }
  }

  @override
  Future<void> syncUser() => _local.syncUser();

  // ── Helpers ──────────────────────────────────────────────────
  static const _types = ['Eau', 'Gaz', 'Electricite'];
  String _typeForIndex(int i) =>
      (i >= 0 && i < _types.length) ? _types[i] : _types[0];

  double _d(dynamic v) {
    if (v == null) return 0.0;
    if (v is num)  return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }
}
