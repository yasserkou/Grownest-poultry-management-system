import 'package:flutter/foundation.dart';
import '../../domain/repositories/hangar_repository.dart';
import '../datasources/hangar_local_ds.dart';
import '../datasources/hangar_remote_ds.dart';

class HangarRepositoryImpl implements HangarRepository {
  final HangarLocalDataSource  _localDs;
  final HangarRemoteDataSource _remoteDs;

  const HangarRepositoryImpl(this._localDs, this._remoteDs);

  @override
  Future<List<Map<String, dynamic>>> getHangars() async {
    try {
      final remoteHangars = await _remoteDs.getHangars();
      await _syncLocalFromRemote(remoteHangars);
      return remoteHangars.map((h) => {
        ...h,
        'isFull':   h['is_full']  ?? false,
        'capacite': h['capacite'] ?? 0,
      }).toList();
    } catch (e) {
      debugPrint('HangarRepo.getHangars remote failed, using local: $e');
      await _localDs.load();
      return _localDs.hangars;
    }
  }

  @override
  Future<Map<String, dynamic>> addHangar(String nom, int capacite) async {
    try {
      final created = await _remoteDs.createHangar(nom, capacite);
      final localMap = {
        'id':        created['id']?.toString() ?? DateTime.now().millisecondsSinceEpoch.toString(),
        'backendId': created['id'],
        'nom':       created['nom']?.toString() ?? nom,
        'capacite':  (created['capacite'] as num?)?.toInt() ?? capacite,
        'isFull':    created['is_full'] ?? false,
      };
      await _localDs.saveHangar(localMap);
      return localMap;
    } catch (e) {
      debugPrint('HangarRepo.addHangar remote failed, adding locally: $e');
      return await _localDs.addHangar(nom, capacite);
    }
  }

  @override
  Future<void> removeHangar(String id) async {
    try {
      final backendId = await _getBackendId(id);
      if (backendId != null) await _remoteDs.deleteHangar(backendId);
    } catch (e) {
      debugPrint('HangarRepo.removeHangar remote failed: $e');
    }
    await _localDs.removeHangar(id);
  }

  @override
  Future<void> renameHangar(String id, String newNom) async {
    try {
      final backendId = await _getBackendId(id);
      if (backendId != null) await _remoteDs.updateHangar(backendId, {'nom': newNom.trim()});
    } catch (e) {
      debugPrint('HangarRepo.renameHangar remote failed: $e');
    }
    await _localDs.renameHangar(id, newNom);
  }

  @override
  Future<void> markFull(String id) async {
    try {
      final backendId = await _getBackendId(id);
      if (backendId != null) await _remoteDs.markFull(backendId);
    } catch (e) {
      debugPrint('HangarRepo.markFull remote failed: $e');
    }
    await _localDs.markFull(id);
  }

  @override
  Future<void> clearHangar(String id) async {
    try {
      final backendId = await _getBackendId(id);
      if (backendId != null) await _remoteDs.clearHangar(backendId);
    } catch (e) {
      debugPrint('HangarRepo.clearHangar remote failed: $e');
    }
    await _localDs.clearHangar(id);
  }

  @override
  void resetForNewUser() => _localDs.resetForNewUser();

  Future<int?> _getBackendId(String localId) async {
    await _localDs.load();
    final h = _localDs.hangars.firstWhere(
      (h) => h['id']?.toString() == localId,
      orElse: () => {},
    );
    final bid = h['backendId'];
    if (bid == null) return null;
    return (bid as num).toInt();
  }

  Future<void> _syncLocalFromRemote(List<Map<String, dynamic>> remoteList) async {
    await _localDs.replaceAll(remoteList.map((h) => {
      'id':        h['id']?.toString() ?? '',
      'backendId': h['id'],
      'nom':       h['nom']?.toString() ?? '',
      'capacite':  (h['capacite'] as num?)?.toInt() ?? 0,
      'isFull':    h['is_full'] ?? false,
    }).toList());
  }
}
