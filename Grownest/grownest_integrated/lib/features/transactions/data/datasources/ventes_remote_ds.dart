import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

/// ─────────────────────────────────────────────────────────────
/// VentesRemoteDataSource — /api/finance/ventes/
/// ─────────────────────────────────────────────────────────────
/// Backend Vente: { id, lot_nom, quantity, price, total, date }
class VentesRemoteDataSource {
  final ApiClient _api;
  const VentesRemoteDataSource(this._api);

  Future<List<Map<String, dynamic>>> getVentes() async {
    final data = await _api.get(ApiConstants.ventes);
    if (data is List) return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    return [];
  }

  Future<Map<String, dynamic>> createVente(Map<String, dynamic> body) async {
    final data = await _api.post(ApiConstants.ventes, body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deleteVente(int id) async {
    await _api.delete(ApiConstants.vente(id));
  }
}
