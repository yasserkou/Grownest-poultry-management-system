import 'package:flutter/foundation.dart';
import '../../domain/repositories/ventes_repository.dart';
import '../datasources/ventes_local_ds.dart';
import '../datasources/ventes_remote_ds.dart';

/// ─────────────────────────────────────────────────────────────
/// VentesRepositoryImpl — Remote-first
/// Backend: /api/finance/ventes/
/// ─────────────────────────────────────────────────────────────
class VentesRepositoryImpl implements VentesRepository {
  final VentesLocalDataSource  _local;
  final VentesRemoteDataSource _remote;

  const VentesRepositoryImpl(this._local, this._remote);

  @override
  Future<List<Map<String, dynamic>>> getVentes() async {
    try {
      final list = await _remote.getVentes();
      // Normalize decimal strings from DRF
      final normalized = list.map(_normalize).toList();
      // Sync local cache
      await _local.replaceAll(normalized);
      return normalized;
    } catch (e) {
      debugPrint('VentesRepo.getVentes remote failed, using local: $e');
      await _local.loadVentes();
      return _local.ventes.toList();
    }
  }

  @override
  Future<void> addVente(Map<String, dynamic> vente) async {
    try {
      final created = await _remote.createVente(vente);
      await _local.addVente(_normalize(created));
    } catch (e) {
      debugPrint('VentesRepo.addVente remote failed, saving locally: $e');
      await _local.addVente(vente);
    }
  }

  @override
  Future<void> removeVente(int index) async {
    await _local.loadVentes();
    if (index < 0 || index >= _local.ventes.length) return;
    final backendId = (_local.ventes[index]['id'] as num?)?.toInt();
    try {
      if (backendId != null) await _remote.deleteVente(backendId);
    } catch (e) {
      debugPrint('VentesRepo.removeVente remote failed: $e');
    }
    await _local.removeVente(index);
  }

  @override
  Future<void> resetForUser() => _local.resetForUser();

  Map<String, dynamic> _normalize(Map<String, dynamic> v) => {
    ...v,
    'price':    _d(v['price']),
    'total':    _d(v['total']),
    'quantity': v['quantity'],
    'lot_nom':  v['lot_nom'] ?? v['lot'] ?? '',
  };

  double _d(dynamic v) {
    if (v == null) return 0.0;
    if (v is num)  return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }
}
