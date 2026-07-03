import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

/// ─────────────────────────────────────────────────────────────
/// AlertsRemoteDataSource — /api/alert/alerts/
/// ─────────────────────────────────────────────────────────────
/// Backend Alert:
/// { id, type(Mortalité|Alimentation), lot, reason, number?, food?, quantity?, created_at }
class AlertsRemoteDataSource {
  final ApiClient _api;
  const AlertsRemoteDataSource(this._api);

  Future<List<Map<String, dynamic>>> getAlerts() async {
    final data = await _api.get(ApiConstants.alerts);
    if (data is List) {
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  Future<void> deleteAlert(int id) async {
    await _api.delete(ApiConstants.alert(id));
  }
}
