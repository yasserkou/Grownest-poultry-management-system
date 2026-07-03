import 'package:flutter/foundation.dart';
import '../../../../core/errors/api_exceptions.dart';
import '../../domain/repositories/poulet_repository.dart';
import '../datasources/poulet_local_ds.dart';
import '../datasources/poulet_remote_ds.dart';

/// ─────────────────────────────────────────────────────────────
/// PouletRepositoryImpl — Remote-first مع Local fallback
/// ─────────────────────────────────────────────────────────────
/// Backend: /api/tracking/lots/  (Lot model + feed_stocks + vaccins)
///
/// Strategy (نفس نمط HangarRepositoryImpl):
///   • getLots():  GET backend → يُحوَّل إلى صيغة local map → cache
///   • addLot():   POST backend → احفظ النتيجة محلياً (مع backendId)
///   • removeLot(): DELETE backend → احذف محلياً
///   • removeLotByHangarId(): يحذف كل اللوطات المرتبطة بهذا الhangar
///   • updateLotByNom(): PATCH/mortality backend → حدّث محلياً
/// ─────────────────────────────────────────────────────────────
class PouletRepositoryImpl implements PouletRepository {
  final PouletLocalDataSource  _localDs;
  final PouletRemoteDataSource _remoteDs;

  const PouletRepositoryImpl(this._localDs, this._remoteDs);

  // ── GET ────────────────────────────────────────────────────
  @override
  Future<List<Map<String, dynamic>>> getLots() async {
    try {
      final remoteLots = await _remoteDs.getLots();
      await _localDs.loadLots();
      final existing = _localDs.lots;

      final mapped = remoteLots.map((lot) {
        final id = lot['id']?.toString() ?? '';
        final prev = existing.firstWhere(
          (l) => l['backendId']?.toString() == id || l['id']?.toString() == id,
          orElse: () => const {},
        );
        return _mapBackendLot(lot, addedToVentes: prev['addedToVentes'] == true);
      }).toList();

      await _localDs.replaceAll(mapped);
      return mapped;
    } catch (e) {
      debugPrint('PouletRepo.getLots remote failed, using local cache: $e');
      await _localDs.loadLots();
      return _localDs.lots;
    }
  }

  // ── ADD ────────────────────────────────────────────────────
  @override
  Future<Map<String, dynamic>> addLot(Map<String, dynamic> raw) async {
    final body = _toCreatePayload(raw);
    try {
      final created = await _remoteDs.createLot(body);
      final mapped = _mapBackendLot(created);
      await _localDs.saveLot(mapped);
      return mapped;
    } catch (e) {
      if (e is ApiException) rethrow; // أخطاء validation يجب أن تظهر للمستخدم
      debugPrint('PouletRepo.addLot remote failed, adding locally: $e');
      await _localDs.addLot(raw);
      return raw;
    }
  }

  // ── REMOVE ─────────────────────────────────────────────────
  @override
  Future<void> removeLot(int index) async {
    await _localDs.loadLots();
    final lots = _localDs.lots;
    if (index < 0 || index >= lots.length) return;
    final backendId = lots[index]['backendId'];

    try {
      if (backendId != null) {
        await _remoteDs.deleteLot((backendId as num).toInt());
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      debugPrint('PouletRepo.removeLot remote failed: $e');
    }
    await _localDs.removeLot(index);
  }

  // ── REMOVE BY HANGAR ───────────────────────────────────────
  @override
  Future<void> removeLotByHangarId(String hangarId) async {
    await _localDs.loadLots();
    final matching = _localDs.lots
        .where((l) => l['hangarId']?.toString() == hangarId)
        .toList();

    for (final lot in matching) {
      final backendId = lot['backendId'];
      try {
        if (backendId != null) {
          await _remoteDs.deleteLot((backendId as num).toInt());
        }
      } catch (e) {
        if (e is ApiException) rethrow;
        debugPrint('PouletRepo.removeLotByHangarId remote failed: $e');
      }
    }
    await _localDs.removeLotByHangarId(hangarId);
  }

  // ── UPDATE ─────────────────────────────────────────────────
  @override
  Future<void> updateLotByNom(Map<String, dynamic> raw) async {
    await _localDs.loadLots();
    final nom = raw['nom']?.toString() ?? '';
    final cached = _localDs.lots.firstWhere(
      (l) => l['nom']?.toString() == nom,
      orElse: () => const {},
    );
    final backendId = cached['backendId'];

    Map<String, dynamic>? backendLot;

    if (backendId != null) {
      final bid = (backendId as num).toInt();
      try {
        // 1) Mortalité: على backend عبر endpoint مخصّص (ينشئ alert + perte مالية)
        final cachedMorts = (cached['morts'] as num?)?.toInt() ?? 0;
        final newMorts = (raw['morts'] as num?)?.toInt() ?? cachedMorts;
        final delta = newMorts - cachedMorts;
        if (delta > 0) {
          final res = await _remoteDs.recordMortality(bid, delta);
          backendLot = res['lot'] as Map<String, dynamic>?;
        }

        // 2) باقي الحقول القابلة للتعديل في Lot
        final body = <String, dynamic>{};
        if (raw['nom'] != null) body['nom'] = raw['nom'];
        if (raw['nombre'] != null) body['nombre'] = raw['nombre'];
        if (raw['prix'] != null) body['prix_achat'] = raw['prix'];
        if (raw['date'] != null) body['date'] = raw['date'];
        if (raw['sold'] != null) body['sold'] = raw['sold'];
        if (raw['bonus'] != null) body['bonus'] = raw['bonus'];
        if (raw['soldAmount'] != null) body['sold_amount'] = raw['soldAmount'];
        if (raw['bonusAmount'] != null) body['bonus_amount'] = raw['bonusAmount'];

        if (body.isNotEmpty) {
          backendLot = await _remoteDs.updateLot(bid, body);
        }
      } catch (e) {
        if (e is ApiException) rethrow;
        debugPrint('PouletRepo.updateLotByNom remote failed: $e');
      }
    }

    // ── دمج النتيجة في الـ local cache مع الحفاظ على foods/vaccins/backendId ──
    final merged = <String, dynamic>{...cached, ...raw};
    merged['backendId'] = cached['backendId'];
    merged['breedId']   = cached['breedId'];
    merged['vaccins']   = cached['vaccins'] ?? raw['vaccins'] ?? [];
    merged['foods']     = cached['foods'] ?? raw['foods'] ?? [];

    if (backendLot != null) {
      merged['morts']          = backendLot['morts'];
      merged['mortPercentage'] = _toNum(backendLot['mort_percentage']);
      merged['nom']            = backendLot['nom'] ?? merged['nom'];
      merged['nombre']         = backendLot['nombre'] ?? merged['nombre'];
      merged['prix']           = _toNum(backendLot['prix_achat']);
      merged['date']           = backendLot['date'] ?? merged['date'];
      merged['jour']           = backendLot['jour'] ?? merged['jour'];
      merged['sold']           = backendLot['sold'] ?? merged['sold'];
      merged['bonus']          = backendLot['bonus'] ?? merged['bonus'];
      merged['soldAmount']     = _toNum(backendLot['sold_amount']);
      merged['bonusAmount']    = _toNum(backendLot['bonus_amount']);
      if (backendLot['feed_stocks'] != null || backendLot['vaccins'] != null) {
        final fresh = _mapBackendLot(backendLot, addedToVentes: merged['addedToVentes'] == true);
        merged['vaccins'] = fresh['vaccins'];
        merged['foods']   = fresh['foods'];
      }
    }

    await _localDs.updateLotByNom(merged);
  }

  // ── SAVE / RESET ───────────────────────────────────────────
  @override
  Future<void> saveLots() => _localDs.saveLots();

  @override
  void resetForNewUser() => _localDs.resetForNewUser();

  // ── Helpers ──────────────────────────────────────────────────

  /// يبني payload الإنشاء المتوافق مع LotSerializer:
  /// { nom, nombre, prix_achat, date, hangar?, breed? }
  Map<String, dynamic> _toCreatePayload(Map<String, dynamic> raw) {
    final body = <String, dynamic>{
      'nom':    raw['nom'],
      'nombre': raw['nombre'],
      'prix_achat': raw['prix_achat'] ?? raw['prix'] ?? 0,
      'date':   raw['date'],
    };

    final hangarRaw = raw['hangar'] ?? raw['hangarId'];
    final hangarId  = _toInt(hangarRaw);
    if (hangarId != null) body['hangar'] = hangarId;

    final breedId = _toInt(raw['breedId']) ?? _toInt(raw['breed']);
    if (breedId != null) body['breed'] = breedId;

    return body;
  }

  int? _toInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    if (v is String) {
      if (v.isEmpty) return null;
      return int.tryParse(v);
    }
    return null;
  }

  /// DRF DecimalField يُرجَع كـ String (مثل "1500.00") — نحوّله لرقم
  num _toNum(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v;
    if (v is String) return num.tryParse(v) ?? 0;
    return 0;
  }

  /// يُحوّل lot من صيغة backend (Lot + feed_stocks + vaccins)
  /// إلى صيغة local map التي يفهمها PouletEntity.fromMap
  Map<String, dynamic> _mapBackendLot(
    Map<String, dynamic> lot, {
    bool addedToVentes = false,
  }) {
    final vaccins = ((lot['vaccins'] as List?) ?? [])
        .map((v) => Map<String, dynamic>.from(v as Map))
        .map((v) => {
              'name':         v['name'],
              'scheduledDay': v['scheduled_day'],
              'isDone':       v['is_done'] == true,
              'isDeleted':    v['is_deleted'] == true,
              'dateDone':     v['date_done'],
              'backendId':    v['id'],
              'vaccinId':     v['vaccin_id'],
            })
        .where((v) => v['isDeleted'] != true)
        .toList();

    final foods = ((lot['feed_stocks'] as List?) ?? [])
        .map((f) => Map<String, dynamic>.from(f as Map))
        .map((f) => {
              'type':      f['feed_type'],
              'quantity':  _toNum(f['quantity']),
              'consumed':  _toNum(f['consumed']),
              'price':     _toNum(f['price']),
              'backendId': f['id'],
            })
        .toList();

    return {
      'id':             lot['id']?.toString() ?? '',
      'backendId':      lot['id'],
      'userId':         '',
      'nom':            lot['nom'],
      'nombre':         lot['nombre'],
      'morts':          lot['morts'],
      'mortPercentage': _toNum(lot['mort_percentage']),
      'prix':           _toNum(lot['prix_achat']),
      'date':           lot['date'],
      'jour':           lot['jour'],
      'breed':          lot['breed_name'],
      'breedId':        lot['breed'],
      'hangarId':       lot['hangar'] == null ? '' : lot['hangar'].toString(),
      'hangarNom':      lot['hangar_nom'],
      'addedToVentes':  addedToVentes,
      'sold':           lot['sold'],
      'bonus':          lot['bonus'],
      'soldAmount':     _toNum(lot['sold_amount']),
      'bonusAmount':    _toNum(lot['bonus_amount']),
      'vaccins':        vaccins,
      'foods':          foods,
    };
  }
}
