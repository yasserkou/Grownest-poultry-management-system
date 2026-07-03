import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

/// ─────────────────────────────────────────────────────────────
/// FacturesRemoteDataSource — /api/finance/factures/
/// ─────────────────────────────────────────────────────────────
/// Backend Facture PK is the type string: Eau | Gaz | Electricite
/// NOT an integer id.
/// Routes:
///   GET  /api/finance/factures/
///   GET  /api/finance/factures/{type}/
///   POST /api/finance/factures/{type}/add-entry/   { amount, date? }
///   POST /api/finance/factures/{type}/undo/
///   POST /api/finance/factures/{type}/reset/
class FacturesRemoteDataSource {
  final ApiClient _api;
  const FacturesRemoteDataSource(this._api);

  Future<List<Map<String, dynamic>>> getFactures() async {
    final data = await _api.get(ApiConstants.factures);
    if (data is List) {
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  /// [type] = 'Eau' | 'Gaz' | 'Electricite'
  Future<Map<String, dynamic>> addEntry(
      String type, double amount, {String? date}) async {
    final body = <String, dynamic>{'amount': amount};
    if (date != null) body['date'] = date;
    final data = await _api.post(ApiConstants.factureEntry(type), body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> undoEntry(String type) async {
    final data = await _api.post(ApiConstants.factureUndo(type));
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> resetFacture(String type) async {
    final data = await _api.post(ApiConstants.factureReset(type));
    return Map<String, dynamic>.from(data as Map);
  }
}
