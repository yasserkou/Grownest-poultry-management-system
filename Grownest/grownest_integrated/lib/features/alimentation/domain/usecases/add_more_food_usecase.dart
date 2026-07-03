import 'package:flutter/foundation.dart';
import '../../../poulets/domain/repositories/poulet_repository.dart';
import '../../data/datasources/alimentation_local_ds.dart';
import '../../data/datasources/alimentation_remote_ds.dart';

// ============================================================
// ADD MORE FOOD USE CASE  (Remote-first)
// POST /api/tracking/feed/  — adds another FeedStock entry
// Backend auto-creates another Finance Depense.
// ============================================================

class AddMoreFoodUseCase {
  final PouletRepository             _pouletRepo;
  final AlimentationRemoteDataSource _remoteDs;
  final AlimentationLocalDataSource  _calc;

  const AddMoreFoodUseCase(this._pouletRepo, this._remoteDs, this._calc);

  Future<Map<String, dynamic>> call({
    required Map<String, dynamic> lot,
    required String               foodType,
    required double               added,
    required double               price,
  }) async {
    final backendId = (lot['backendId'] as num?)?.toInt();

    if (backendId != null) {
      try {
        await _remoteDs.createFeed({
          'lot':       backendId,
          'feed_type': foodType,
          'quantity':  added,
          'price':     price,
        });
      } catch (e) {
        debugPrint('AddMoreFoodUseCase remote failed, continuing locally: $e');
      }
    }

    final updatedLot = _calc.addMoreFood(lot, foodType, added, price);
    await _pouletRepo.updateLotByNom(updatedLot);
    return updatedLot;
  }
}
