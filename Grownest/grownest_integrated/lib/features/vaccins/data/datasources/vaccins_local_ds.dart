import '../../../poulets/data/datasources/poulet_local_ds.dart';
import '../models/vaccin_model.dart';

// ============================================================
// VACCINS LOCAL DATA SOURCE
//
// ✅ READS: await _pouletDs.loadLots() first (idempotent)
//    Guarantees _pouletDs._lots is populated from SharedPreferences
//    before extracting vaccins
//
// ✅ WRITES: via _pouletDs.updateLotByNom() — single write path
//    Updates _pouletDs._lots (memory) + SharedPreferences atomically
//    Prevents race where _pouletDs.saveLots() would overwrite vaccins
// ============================================================

class VaccinsLocalDataSource {
  final PouletLocalDataSource _pouletDs;
  const VaccinsLocalDataSource(this._pouletDs);

  // ── READ — idempotent load before extracting vaccins ─────
  Future<List<VaccinModel>> loadAll() async {
    // loadLots() is idempotent — returns immediately if already loaded
    await _pouletDs.loadLots();

    final result = <VaccinModel>[];
    for (final lot in _pouletDs.lots) {
      final lotId   = lot['nom']?.toString() ?? '';
      final rawList = lot['vaccins'] as List? ?? [];
      for (final raw in rawList) {
        if (raw is! Map) continue;
        final m = Map<String, dynamic>.from(raw)..['lot'] = lotId;
        result.add(VaccinModel.fromMap(m));
      }
    }
    return result;
  }

  // ── WRITE — via PouletLocalDS to avoid race condition ────
  Future<void> saveAll(List<VaccinModel> vaccins) async {
    await _pouletDs.loadLots(); // ensure _lots is populated
    final byLot = <String, List<VaccinModel>>{};
    for (final v in vaccins) {
      byLot.putIfAbsent(v.lotId, () => []).add(v);
    }
    for (final lotId in byLot.keys) {
      final idx = _pouletDs.lots.indexWhere((l) => l['nom'] == lotId);
      if (idx < 0) continue;
      final updatedLot = {
        ...Map<String, dynamic>.from(_pouletDs.lots[idx]),
        'vaccins': byLot[lotId]!.map((v) => v.toMap()).toList(),
      };
      await _pouletDs.updateLotByNom(updatedLot);
    }
  }
}
