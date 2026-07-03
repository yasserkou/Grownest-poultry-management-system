import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

class HangarRemoteDataSource {
  final ApiClient _api;
  const HangarRemoteDataSource(this._api);

  Future<List<Map<String, dynamic>>> getHangars() async {
    final data = await _api.get(ApiConstants.hangars);
    if (data is List) {
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  /// POST /api/tracking/hangars/  —  body: { "nom": "...", "capacite": 1000 }
  Future<Map<String, dynamic>> createHangar(String nom, int capacite) async {
    final data = await _api.post(
      ApiConstants.hangars,
      body: {'nom': nom, 'capacite': capacite},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> updateHangar(int id, Map<String, dynamic> body) async {
    final data = await _api.patch(ApiConstants.hangar(id), body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deleteHangar(int id) async {
    await _api.delete(ApiConstants.hangar(id));
  }

  Future<Map<String, dynamic>> markFull(int id) async {
    final data = await _api.post(ApiConstants.hangarMarkFull(id));
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> clearHangar(int id) async {
    final data = await _api.post(ApiConstants.hangarClear(id));
    return Map<String, dynamic>.from(data as Map);
  }
}
