import 'package:flutter/foundation.dart';
import '../../../poulets/domain/repositories/poulet_repository.dart';
import '../../data/datasources/alimentation_local_ds.dart';
import '../../data/datasources/alimentation_remote_ds.dart';

// ============================================================
// RECORD CONSUMPTION USE CASE  (Remote-first)
// POST /api/tracking/feed/{id}/consume/  { amount: double }
// Backend updates FeedStock.consumed + triggers low-stock alert
// ============================================================

class RecordConsumptionUseCase {
  final PouletRepository             _pouletRepo;
  final AlimentationRemoteDataSource _remoteDs;
  final AlimentationLocalDataSource  _calc;

  const RecordConsumptionUseCase(
      this._pouletRepo, this._remoteDs, this._calc);

  Future<({Map<String, dynamic> updatedLot, double newQty})> call({
    required Map<String, dynamic> lot,
    required String               foodType,
    required double               consumed,
  }) async {
    // Find backendId of this food entry in the lot's foods list
    final foods   = (lot['foods'] as List? ?? []);
    final food    = foods.firstWhere(
      (f) => f['type']?.toString() == foodType,
      orElse: () => <String, dynamic>{},
    );
    final feedBackendId = (food['backendId'] as num?)?.toInt();

    if (feedBackendId != null) {
      try {
        await _remoteDs.consumeFeed(feedBackendId, consumed);
      } catch (e) {
        debugPrint('RecordConsumptionUseCase remote failed, continuing locally: $e');
      }
    }

    final updatedLot = _calc.recordConsumption(lot, foodType, consumed);
    await _pouletRepo.updateLotByNom(updatedLot);

    final updatedFoods = updatedLot['foods'] as List? ?? [];
    final updatedFood  = updatedFoods.firstWhere(
        (f) => f['type'] == foodType, orElse: () => <String, dynamic>{});
    final newQty = (updatedFood['quantity'] as num?)?.toDouble() ?? 0;

    return (updatedLot: updatedLot, newQty: newQty);
  }
}
