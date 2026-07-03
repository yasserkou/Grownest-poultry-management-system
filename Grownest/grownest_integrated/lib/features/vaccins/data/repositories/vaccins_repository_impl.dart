import 'package:flutter/foundation.dart';
import '../../domain/entities/vaccin_entity.dart';
import '../../domain/repositories/vaccins_repository.dart';
import '../datasources/vaccins_local_ds.dart';
import '../datasources/vaccins_remote_ds.dart';
import '../mappers/vaccin_mapper.dart';
import '../models/vaccin_model.dart';
import '../../../poulets/data/datasources/poulet_local_ds.dart';

/// ─────────────────────────────────────────────────────────────
/// VaccinsRepositoryImpl — Remote-first with local fallback
/// ─────────────────────────────────────────────────────────────
/// Backend stores vaccin records per-lot (auto-generated on lot creation).
/// We pull them from the already-fetched lots cache (PouletLocalDS)
/// which contains nested `vaccins` from the LotWithFeedsSerializer.
/// For mark-done / delete we call the backend directly.
/// ─────────────────────────────────────────────────────────────
class VaccinsRepositoryImpl implements VaccinsRepository {
  final VaccinsLocalDataSource  _localDs;
  final VaccinsRemoteDataSource _remoteDs;
  final PouletLocalDataSource   _pouletDs;

  const VaccinsRepositoryImpl(this._localDs, this._remoteDs, this._pouletDs);

  // ── GET ────────────────────────────────────────────────────
  @override
  Future<List<VaccinEntity>> getVaccins() async {
    // The lot list cache already has nested vaccins from GET /api/tracking/lots/
    // (because we use LotWithFeedsSerializer on the backend).
    // Just read from local cache — PouletNotifier already refreshed it.
    return VaccinMapper.toEntityList(await _localDs.loadAll());
  }

  // ── SAVE (mark done / delete) ──────────────────────────────
  @override
  Future<void> saveVaccins(List<VaccinEntity> vaccins) async {
    // 1) Persist locally (updates lot's vaccins list in SharedPrefs)
    await _localDs.saveAll(VaccinMapper.toModelList(vaccins));
  }

  // ── MARK DONE via backend ──────────────────────────────────
  Future<void> markDoneRemote(VaccinEntity vaccin) async {
    final backendId = _findBackendId(vaccin);
    if (backendId == null) {
      debugPrint('VaccinsRepo.markDoneRemote: no backendId for ${vaccin.id}');
      return;
    }
    try {
      final dateDone = vaccin.dateDone?.substring(0, 10) ??
          DateTime.now().toString().substring(0, 10);
      await _remoteDs.markDone(backendId, dateDone: dateDone);
    } catch (e) {
      debugPrint('VaccinsRepo.markDoneRemote failed (will retry next sync): $e');
    }
  }

  // ── DELETE via backend ─────────────────────────────────────
  Future<void> deleteRemote(VaccinEntity vaccin) async {
    final backendId = _findBackendId(vaccin);
    if (backendId == null) {
      debugPrint('VaccinsRepo.deleteRemote: no backendId for ${vaccin.id}');
      return;
    }
    try {
      await _remoteDs.deleteVaccin(backendId);
    } catch (e) {
      debugPrint('VaccinsRepo.deleteRemote failed: $e');
    }
  }

  // ── Helper: look up backendId from local cache ─────────────
  int? _findBackendId(VaccinEntity vaccin) {
    for (final lot in _pouletDs.lots) {
      if (lot['nom']?.toString() != vaccin.lotId) continue;
      for (final v in (lot['vaccins'] as List? ?? [])) {
        if (v is! Map) continue;
        final vMap = Map<String, dynamic>.from(v);
        // The mapper stores backendId in the local cache
        final bid = (vMap['backendId'] as num?)?.toInt();
        if (bid != null) {
          final scheduledDay = (vMap['scheduledDay'] as num?)?.toInt() ?? 0;
          if (scheduledDay == vaccin.scheduledDay) return bid;
        }
      }
    }
    return null;
  }
}
