import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

/// ─────────────────────────────────────────────────────────────
/// VaccinsRemoteDataSource — /api/tracking/vaccins/
/// ─────────────────────────────────────────────────────────────
/// Backend VaccinRecord model:
/// { id, vaccin_id, lot, name, scheduled_day, is_done, is_deleted, date_done }
///
/// IMPORTANT:
///   - إنشاء vaccins يتم تلقائياً عند POST /lots/
///   - للإعادة: POST /lots/{id}/generate-vaccins/
///   - حذف مباشر عبر DELETE يعمل بـ soft delete (is_deleted=true)
class VaccinsRemoteDataSource {
  final ApiClient _api;
  const VaccinsRemoteDataSource(this._api);

  /// GET /api/tracking/vaccins/?lot_id={id}
  Future<List<Map<String, dynamic>>> getVaccinsForLot(int lotId) async {
    final data = await _api.get(
      ApiConstants.vaccins,
      queryParams: {'lot_id': lotId.toString()},
    );
    if (data is List) {
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }

  /// POST /api/tracking/vaccins/{id}/mark-done/
  /// Body: { date_done?: string (YYYY-MM-DD) }
  Future<Map<String, dynamic>> markDone(int vaccinId, {String? dateDone}) async {
    final body = <String, dynamic>{};
    if (dateDone != null) body['date_done'] = dateDone;
    final data = await _api.post(ApiConstants.vaccinMarkDone(vaccinId), body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  /// DELETE /api/tracking/vaccins/{id}/  — soft delete
  Future<void> deleteVaccin(int vaccinId) async {
    await _api.delete(ApiConstants.vaccin(vaccinId));
  }

  /// GET /api/tracking/breed-types/
  Future<List<Map<String, dynamic>>> getBreedTypes() async {
    final data = await _api.get(ApiConstants.breedTypes);
    if (data is List) {
      return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    }
    return [];
  }
}
