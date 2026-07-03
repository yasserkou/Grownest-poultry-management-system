import 'package:flutter/foundation.dart';
import '../../domain/entities/alert.dart';
import '../../domain/repositories/alerts_repository.dart';
import '../datasources/alerts_local_ds.dart';
import '../datasources/alerts_remote_ds.dart';
import '../mappers/alert_mapper.dart';
import '../models/alert_model.dart';

class AlertsRepositoryImpl implements AlertsRepository {
  final AlertsLocalDataSource  _local;
  final AlertsRemoteDataSource _remote;

  const AlertsRepositoryImpl(this._local, this._remote);

  static String _normLot(String v)    => v.isNotEmpty ? v : 'Inconnu';
  static String _normFood(String v)   => v.isNotEmpty ? v : 'Non défini';
  static String _normReason(String v) => v.isNotEmpty ? v : 'Cause inconnue';
  static String _normDate(String v)   =>
      v.isNotEmpty ? v : DateTime.now().toIso8601String();

  // ── GET ──────────────────────────────────────────────────
  @override
  Future<List<AlertEntity>> getAlerts() async {
    try {
      final remoteList = await _remote.getAlerts();
      final mapped = remoteList.map(_mapBackendAlert).toList();
      await _local.replaceAll(mapped.map(_entityToMap).toList());
      return mapped;
    } catch (e) {
      debugPrint('AlertsRepo.getAlerts remote failed, using local: $e');
      await _local.loadAlerts();
      return AlertMapper.fromMapList(_local.alerts.toList());
    }
  }

  // ── ADD GENERIC (vaccin + any future type) ───────────────
  @override
  Future<AlertEntity> addAlert(AlertEntity alert) async {
    await _local.loadAlerts();
    final saved = await _local.insertAlert(_entityToMap(alert));
    return AlertMapper.fromMap(saved);
  }

  // ── ADD ALIMENTATION ─────────────────────────────────────
  @override
  Future<AlertEntity> addAlimentationAlert({
    required String lot,
    required String food,
    required double quantity,
    required String date,
  }) async {
    await _local.loadAlerts();
    final normalizedLot  = _normLot(lot);
    final normalizedFood = _normFood(food);
    final normalizedDate = _normDate(date);
    final reason = quantity <= 0 ? 'Stock terminé' : 'Stock faible';

    final isDuplicate = _local.alerts.any((a) =>
        a['type'] == 'alimentation' &&
        a['lot']  == normalizedLot  &&
        a['reason'] == reason       &&
        a['date'] == normalizedDate);
    if (isDuplicate) {
      final existing = _local.alerts.firstWhere((a) =>
          a['type'] == 'alimentation' && a['lot'] == normalizedLot &&
          a['reason'] == reason && a['date'] == normalizedDate);
      return AlertMapper.fromMap(existing);
    }

    final model = AlertModel(
      id:       DateTime.now().millisecondsSinceEpoch.toString(),
      type:     'alimentation',
      lot:      normalizedLot,
      food:     normalizedFood,
      quantity: quantity,
      reason:   reason,
      date:     normalizedDate,
    );
    final saved = await _local.insertAlert(model.toMap());
    return AlertMapper.fromMap(saved);
  }

  // ── ADD MORTALITY ─────────────────────────────────────────
  @override
  Future<AlertEntity> addMortalityAlert({
    required String lot,
    required String reason,
    required int    number,
    required String date,
  }) async {
    await _local.loadAlerts();
    final normalizedLot    = _normLot(lot);
    final normalizedReason = _normReason(reason);
    final normalizedDate   = _normDate(date);

    final isDuplicate = _local.alerts.any((a) =>
        a['type']   == 'mortality'      &&
        a['lot']    == normalizedLot    &&
        a['reason'] == normalizedReason &&
        a['date']   == normalizedDate);
    if (isDuplicate) {
      final existing = _local.alerts.firstWhere((a) =>
          a['type'] == 'mortality' && a['lot'] == normalizedLot &&
          a['reason'] == normalizedReason && a['date'] == normalizedDate);
      return AlertMapper.fromMap(existing);
    }

    final model = AlertModel(
      id:     DateTime.now().millisecondsSinceEpoch.toString(),
      type:   'mortality',
      lot:    normalizedLot,
      number: number,
      reason: normalizedReason,
      date:   normalizedDate,
    );
    final saved = await _local.insertAlert(model.toMap());
    return AlertMapper.fromMap(saved);
  }

  // ── REMOVE ────────────────────────────────────────────────
  @override
  Future<void> removeAt(int index) async {
    await _local.loadAlerts();
    if (index < 0 || index >= _local.alerts.length) return;
    final backendId = (_local.alerts[index]['id'] as num?)?.toInt();
    try {
      if (backendId != null) await _remote.deleteAlert(backendId);
    } catch (e) {
      debugPrint('AlertsRepo.removeAt remote failed: $e');
    }
    await _local.removeAt(index);
  }

  @override
  void resetForNewUser() => _local.resetForNewUser();

  // ── Helpers ───────────────────────────────────────────────
  Map<String, dynamic> _entityToMap(AlertEntity e) => {
    'id':           e.id,
    'userId':       e.userId,
    'type':         e.type,
    'lot':          e.lot,
    'food':         e.food,
    'quantity':     e.quantity,
    'number':       e.number,
    'reason':       e.reason,
    'date':         e.date,
    'vaccinName':   e.vaccinName,
    'scheduledDay': e.scheduledDay,
  };

  AlertEntity _mapBackendAlert(Map<String, dynamic> a) {
    final type = (a['type'] as String?)?.toLowerCase() ?? '';
    return AlertEntity(
      id:       a['id']?.toString() ?? '',
      type:     type,
      lot:      a['lot']?.toString() ?? '',
      food:     a['food']?.toString(),
      quantity: _d(a['quantity']),
      reason:   a['reason']?.toString() ?? '',
      number:   (a['number'] as num?)?.toInt() ?? 0,
      date:     a['created_at']?.toString().substring(0, 10) ??
                a['date']?.toString() ?? '',
    );
  }

  double _d(dynamic v) {
    if (v == null)   return 0.0;
    if (v is num)    return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }
}
