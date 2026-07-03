import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

/// ─────────────────────────────────────────────────────────────
/// AlimentationRemoteDataSource — /api/tracking/feed/
/// ─────────────────────────────────────────────────────────────
/// Backend FeedStock model:
/// { id, lot, feed_type, quantity, consumed, price, date, remaining, is_empty }
class AlimentationRemoteDataSource {
  final ApiClient _api;
  const AlimentationRemoteDataSource(this._api);

  /// GET /api/tracking/feed/?lot_id={id}
  Future<List<Map<String, dynamic>>> getFeedForLot(int lotId) async {
    final data = await _api.get(
      ApiConstants.feed,
      queryParams: {'lot_id': lotId.toString()},
    );
    if (data is List) {
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  /// POST /api/tracking/feed/
  /// Body: { lot: int, feed_type: string, quantity: double, price: double }
  /// Backend enregistre automatiquement comme dépense dans Finance
  Future<Map<String, dynamic>> createFeed(Map<String, dynamic> body) async {
    final data = await _api.post(ApiConstants.feed, body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  /// POST /api/tracking/feed/{id}/consume/
  /// Body: { amount: double }
  Future<Map<String, dynamic>> consumeFeed(int feedId, double amount) async {
    final data = await _api.post(
      ApiConstants.feedConsume(feedId),
      body: {'amount': amount},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  /// DELETE /api/tracking/feed/{id}/
  Future<void> deleteFeed(int feedId) async {
    await _api.delete(ApiConstants.feedItem(feedId));
  }
}
