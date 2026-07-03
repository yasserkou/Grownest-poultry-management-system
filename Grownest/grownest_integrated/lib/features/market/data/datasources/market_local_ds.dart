import 'package:flutter/foundation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../shared/services/auth_service.dart';
import '../../../../shared/services/local_storage_service.dart';

class MarketLocalDataSource {
  final AuthService _authService;
  final LocalStorageService _storage;

  MarketLocalDataSource(this._authService, this._storage);

  // ─── Global ads list (all farmers) ───────────────────────
  final List<Map<String, dynamic>> _ads = [];
  List<Map<String, dynamic>> get ads => List.unmodifiable(_ads);

  // ─── Per-buyer favorites ──────────────────────────────────
  // favorites are stored per-buyer: 'market_favs_<buyerId>' → Set<adId>
  final Set<String> _favIds = {};

  bool _isLoaded = false;
  String? _lastUserId;

  // ─── Keys ─────────────────────────────────────────────────
  // ALL ads from ALL farmers live under this one global key
  static const String _globalAdsKey = 'market_ads_global';

  String get _currentUserId => _authService.getCurrentUserId() ?? 'guest';
  String get _favKey => 'market_favs_$_currentUserId';

  // ─── Reset when user changes ──────────────────────────────
  void _checkUserChange() {
    final uid = _currentUserId;
    if (_lastUserId != uid) {
      _lastUserId = uid;
      _isLoaded = false;
      _ads.clear();
      _favIds.clear();
    }
  }

  // ─── LOAD ─────────────────────────────────────────────────
  Future<void> loadAds() async {
    _checkUserChange();
    if (_isLoaded) return;
    try {
      // Load all ads (global)
      final rawAds = _storage.getList(_globalAdsKey);
      _ads
        ..clear()
        ..addAll(rawAds!.map((ad) => Map<String, dynamic>.from(ad)));

      // Load this user's favorites
      _favIds.clear();
      final rawFavs = _storage.getList(_favKey);
      for (final f in rawFavs!) {
        if (f['id'] != null) _favIds.add(f['id'].toString());
      }

      _isLoaded = true;
    } catch (e) {
      debugPrint('loadAds error: $e');
      _ads.clear();
      _isLoaded = true;
    }
  }

  // ─── READ: ads visible to current user ───────────────────
  // Farmer → only their own ads
  // Buyer  → all ads, enriched with isFav flag
  List<Map<String, dynamic>> getVisibleAds(String userType) {
    if (userType == 'farmer') {
      return _ads
          .where((ad) => ad['ownerId'] == _currentUserId)
          .map((ad) => {...ad, 'isFav': false})
          .toList();
    }
    // buyer: all ads + isFav flag
    return _ads
        .map((ad) => {...ad, 'isFav': _favIds.contains(ad['id']?.toString())})
        .toList();
  }

  // ─── SAVE global ads ──────────────────────────────────────
  Future<void> _saveAds() async {
    await _storage.setList(_globalAdsKey, _ads);
  }

  // ─── SAVE favorites ───────────────────────────────────────
  Future<void> _saveFavs() async {
    await _storage.setList(
      _favKey,
      _favIds.map((id) => <String, dynamic>{'id': id}).toList(),
    );
  }

  // ─── ADD ──────────────────────────────────────────────────
  Future<void> addAd(Map<String, dynamic> ad) async {
    if (!_isLoaded) await loadAds();
    _ads.insert(0, {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      ...Map<String, dynamic>.from(ad),
      'ownerId': _currentUserId,
      'createdAt': DateTime.now().toIso8601String(),
    });
    await _saveAds();
  }

  // ─── UPDATE (edit) — only own ad ─────────────────────────
  Future<void> updateAd(String id, Map<String, dynamic> updated) async {
    if (!_isLoaded) await loadAds();
    final idx = _ads.indexWhere((a) => a['id'] == id);
    if (idx == -1) return;
    // Security: only the owner can update
    if (_ads[idx]['ownerId'] != _currentUserId) return;
    _ads[idx] = {
      ..._ads[idx],
      ...Map<String, dynamic>.from(updated),
      // preserve immutable fields
      'id': id,
      'ownerId': _ads[idx]['ownerId'],
      'createdAt': _ads[idx]['createdAt'],
    };
    await _saveAds();
  }

  // ─── REMOVE — only own ad ─────────────────────────────────
  Future<void> removeAdById(String id) async {
    if (!_isLoaded) await loadAds();
    final idx = _ads.indexWhere((a) => a['id'] == id);
    if (idx == -1) return;
    // Security: only the owner can delete
    if (_ads[idx]['ownerId'] != _currentUserId) return;
    _ads.removeAt(idx);
    await _saveAds();
  }

  // ─── TOGGLE FAVORITE — buyers only ───────────────────────
  Future<void> toggleFavoriteById(String id) async {
    if (!_isLoaded) await loadAds();
    if (_favIds.contains(id)) {
      _favIds.remove(id);
    } else {
      _favIds.add(id);
    }
    await _saveFavs();
  }

  // ─── Remote-sync helpers ──────────────────────────────────
  Future<void> replaceAll(List<Map<String, dynamic>> items) async {
    _lastUserId ??= _currentUserId;
    _ads
      ..clear()
      ..addAll(items.map((ad) => Map<String, dynamic>.from(ad)));
    // Rebuild favIds from the isFav flag on each ad
    _favIds
      ..clear()
      ..addAll(items
          .where((a) => a['isFav'] == true)
          .map((a) => a['id']?.toString() ?? '')
          .where((id) => id.isNotEmpty));
    _isLoaded = true;
    await _saveAds();
    await _saveFavs();
  }

  Future<void> addAdFromRemote(Map<String, dynamic> ad) async {
    if (!_isLoaded) await loadAds();
    final id = ad['id']?.toString() ?? '';
    final idx = _ads.indexWhere((a) => a['id']?.toString() == id);
    if (idx >= 0) {
      _ads[idx] = Map<String, dynamic>.from(ad);
    } else {
      _ads.insert(0, Map<String, dynamic>.from(ad));
    }
    await _saveAds();
  }
}
