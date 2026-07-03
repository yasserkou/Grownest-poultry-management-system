import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

/// ─────────────────────────────────────────────────────────────
/// MarketRemoteDataSource — /api/market/ads/
/// Backend Ad model:
/// { id, title, quantity, price, total, location, phone, lat, lng,
///   image, owner, is_favourite, created_at }
/// ─────────────────────────────────────────────────────────────
class MarketRemoteDataSource {
  final ApiClient _api;
  const MarketRemoteDataSource(this._api);

  /// GET /api/market/ads/
  Future<List<Map<String, dynamic>>> getAds() async {
    final data = await _api.get(ApiConstants.marketAds);
    if (data is List) {
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  /// GET /api/market/favourites/ → Set of favourite ad ids
  Future<Set<int>> getFavouriteIds() async {
    try {
      final data = await _api.get(ApiConstants.favourites);
      if (data is List) {
        return data
            .map((e) => (e['ad'] ?? e['id'] ?? e))
            .whereType<int>()
            .toSet();
      }
    } catch (_) {}
    return {};
  }

  /// POST /api/market/ads/
  Future<Map<String, dynamic>> createAd(Map<String, dynamic> body) async {
    final payload = <String, dynamic>{
      'title':    body['title'],
      'quantity': body['quantity'],
      'price':    body['price'],
      if (body['location']  != null) 'location':  body['location'],
      if (body['phone']     != null) 'phone':      body['phone'],
      if (body['lat']       != null) 'lat':        body['lat'],
      if (body['lng']       != null) 'lng':        body['lng'],
    };
    final data = await _api.post(ApiConstants.marketAds, body: payload);
    return Map<String, dynamic>.from(data as Map);
  }

  /// PATCH /api/market/ads/{id}/
  Future<Map<String, dynamic>> updateAd(
      int id, Map<String, dynamic> body) async {
    final data = await _api.patch(ApiConstants.marketAd(id), body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  /// DELETE /api/market/ads/{id}/
  Future<void> deleteAd(int id) async {
    await _api.delete(ApiConstants.marketAd(id));
  }

  /// POST /api/market/ads/{id}/toggle-favourite/
  Future<void> toggleFavourite(int id) async {
    await _api.post(ApiConstants.marketAdToggleFavourite(id));
  }
}
