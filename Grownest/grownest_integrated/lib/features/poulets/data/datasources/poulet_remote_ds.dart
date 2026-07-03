import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

/// ─────────────────────────────────────────────────────────────
/// PouletRemoteDataSource — /api/tracking/lots/
/// ─────────────────────────────────────────────────────────────
/// يتعامل مع Lot model في الـ backend:
/// { id, nom, nombre, morts, sold, bonus, sold_amount, bonus_amount,
///   prix_achat, date, hangar, breed, restants, mort_percentage, jour,
///   hangar_nom, breed_name }
class PouletRemoteDataSource {
  final ApiClient _api;
  const PouletRemoteDataSource(this._api);

  /// GET /api/tracking/lots/
  Future<List<Map<String, dynamic>>> getLots() async {
    final data = await _api.get(ApiConstants.lots);
    if (data is List) {
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  /// GET /api/tracking/lots/{id}/  — يُرجع lot مع feed_stocks و vaccins
  Future<Map<String, dynamic>> getLot(int id) async {
    final data = await _api.get(ApiConstants.lot(id));
    return Map<String, dynamic>.from(data as Map);
  }

  /// POST /api/tracking/lots/
  /// Body: { nom, nombre, prix_achat, date, hangar?, breed? }
  /// Backend يُعيّن user تلقائياً من request.user
  /// Backend يُنشئ vaccination schedule تلقائياً
  Future<Map<String, dynamic>> createLot(Map<String, dynamic> body) async {
    final data = await _api.post(ApiConstants.lots, body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  /// PATCH /api/tracking/lots/{id}/
  Future<Map<String, dynamic>> updateLot(int id, Map<String, dynamic> body) async {
    final data = await _api.patch(ApiConstants.lot(id), body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  /// DELETE /api/tracking/lots/{id}/
  Future<void> deleteLot(int id) async {
    await _api.delete(ApiConstants.lot(id));
  }

  /// POST /api/tracking/lots/{id}/mortality/
  /// Body: { morts_today: int, reason?: string }
  Future<Map<String, dynamic>> recordMortality(
      int lotId, int mortsToday, {String? reason}) async {
    final body = <String, dynamic>{'morts_today': mortsToday};
    if (reason != null && reason.isNotEmpty) body['reason'] = reason;
    final data = await _api.post(ApiConstants.lotMortality(lotId), body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  /// POST /api/tracking/lots/{id}/generate-vaccins/
  Future<Map<String, dynamic>> generateVaccins(int lotId) async {
    final data = await _api.post(ApiConstants.lotGenerateVaccins(lotId));
    return Map<String, dynamic>.from(data as Map);
  }
}
