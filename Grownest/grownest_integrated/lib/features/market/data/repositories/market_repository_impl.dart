import 'package:flutter/foundation.dart';
import '../../domain/repositories/market_repository.dart';
import '../datasources/market_local_ds.dart';
import '../datasources/vente_remote_ds.dart';

/// ─────────────────────────────────────────────────────────────
/// MarketRepositoryImpl — Remote-first
/// Backend: /api/market/ads/  { id, title, quantity, price, location, phone, lat, lng, owner, is_favourite }
/// ─────────────────────────────────────────────────────────────
class MarketRepositoryImpl implements MarketRepository {
  final MarketLocalDataSource _local;
  final MarketRemoteDataSource _remote;

  const MarketRepositoryImpl(this._local, this._remote);

  @override
  Future<void> init() => _local.loadAds();

  @override
  Future<List<Map<String, dynamic>>> getAds(String userType) async {
    try {
      final remoteAds = await _remote.getAds();
      final favIds    = await _remote.getFavouriteIds();
      final mapped    = remoteAds.map((ad) => _normalize(ad, favIds: favIds)).toList();
      await _local.replaceAll(mapped);
      return mapped;
    } catch (e) {
      debugPrint('MarketRepo.getAds remote failed, using local: $e');
      await _local.loadAds();
      return _local.getVisibleAds(userType);
    }
  }

  @override
  Future<void> addAd(Map<String, dynamic> ad) async {
    try {
      final created = await _remote.createAd(ad);
      final mapped  = _normalize(created);
      await _local.addAdFromRemote(mapped);
    } catch (e) {
      debugPrint('MarketRepo.addAd remote failed, saving locally: $e');
      await _local.addAd(ad);
    }
  }

  @override
  Future<void> updateAd(String id, Map<String, dynamic> updated) async {
    final backendId = _toInt(id);
    try {
      if (backendId != null) {
        final res = await _remote.updateAd(backendId, updated);
        await _local.updateAd(id, _normalize(res));
      } else {
        await _local.updateAd(id, updated);
      }
    } catch (e) {
      debugPrint('MarketRepo.updateAd remote failed, updating locally: $e');
      await _local.updateAd(id, updated);
    }
  }

  @override
  Future<void> removeAdById(String id) async {
    final backendId = _toInt(id);
    try {
      if (backendId != null) await _remote.deleteAd(backendId);
    } catch (e) {
      debugPrint('MarketRepo.removeAdById remote failed: $e');
    }
    await _local.removeAdById(id);
  }

  @override
  Future<void> toggleFavoriteById(String id) async {
    final backendId = _toInt(id);
    try {
      if (backendId != null) await _remote.toggleFavourite(backendId);
    } catch (e) {
      debugPrint('MarketRepo.toggleFavoriteById remote failed: $e');
    }
    await _local.toggleFavoriteById(id);
  }

  // ── Helpers ──────────────────────────────────────────────────
  Map<String, dynamic> _normalize(Map<String, dynamic> ad,
      {Set<int> favIds = const {}}) {
    final id = ad['id'];
    return {
      'id':        id?.toString() ?? '',
      'backendId': id,
      'title':     ad['title']?.toString() ?? '',
      'quantity':  _toNum(ad['quantity']).toDouble(),
      'price':     _toNum(ad['price']).toDouble(),
      'total':     _toNum(ad['total']).toDouble(),
      'date':      ad['created_at']?.toString().substring(0, 10) ??
                   ad['date']?.toString() ?? '',
      'ownerId':   (ad['owner'] ?? ad['owner_id'])?.toString() ?? '',
      'imagePath': ad['image']?.toString() ?? ad['imagePath']?.toString(),
      'location':  ad['location']?.toString() ?? '',
      'phone':     ad['phone']?.toString() ?? '',
      'isFav':     ad['is_favourite'] == true || favIds.contains(_toInt(id?.toString())),
      'lat':       _toNum(ad['lat']).toDouble(),
      'lng':       _toNum(ad['lng']).toDouble(),
    };
  }

  int? _toInt(String? v) {
    if (v == null || v.isEmpty) return null;
    return int.tryParse(v);
  }

  num _toNum(dynamic v) {
    if (v == null) return 0;
    if (v is num)  return v;
    if (v is String) return num.tryParse(v) ?? 0;
    return 0;
  }
}
