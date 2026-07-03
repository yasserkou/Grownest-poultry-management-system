import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

/// ─────────────────────────────────────────────────────────────
/// DepensesRemoteDataSource — /api/finance/depenses/
/// ─────────────────────────────────────────────────────────────
/// Backend Depense: { id, type, name, lot, price, quantity, total, date }
class DepensesRemoteDataSource {
  final ApiClient _api;
  const DepensesRemoteDataSource(this._api);

  Future<List<Map<String, dynamic>>> getDepenses() async {
    final data = await _api.get(ApiConstants.depenses);
    if (data is List) return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    return [];
  }

  Future<Map<String, dynamic>> createDepense(Map<String, dynamic> body) async {
    final data = await _api.post(ApiConstants.depenses, body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deleteDepense(int id) async {
    await _api.delete(ApiConstants.depense(id));
  }
}
