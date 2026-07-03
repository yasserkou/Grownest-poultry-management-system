import 'package:flutter/foundation.dart';
import '../../../poulets/domain/repositories/poulet_repository.dart';
import '../../data/datasources/alimentation_local_ds.dart';
import '../../data/datasources/alimentation_remote_ds.dart';

// ============================================================
// ADD FOOD EXPENSE USE CASE  (Remote-first)
// POST /api/tracking/feed/
// Backend auto-creates a Finance Depense for the feed purchase.
// ============================================================

class AddFoodExpenseUseCase {
  final PouletRepository            _pouletRepo;
  final AlimentationRemoteDataSource _remoteDs;
  final AlimentationLocalDataSource  _calc;

  const AddFoodExpenseUseCase(
      this._pouletRepo, this._remoteDs, this._calc);

  Future<Map<String, dynamic>> call({
    required Map<String, dynamic> lot,
    required String               foodType,
    required double               quantity,
    required double               price,
  }) async {
    final backendId = (lot['backendId'] as num?)?.toInt();

    Map<String, dynamic>? createdFeed;
    if (backendId != null) {
      try {
        createdFeed = await _remoteDs.createFeed({
          'lot':       backendId,
          'feed_type': foodType,
          'quantity':  quantity,
          'price':     price,
        });
      } catch (e) {
        debugPrint('AddFoodExpenseUseCase remote failed, continuing locally: $e');
      }
    }

    // Build updatedLot with backendId stored in food entry
    final foodEntry = <String, dynamic>{
      'type':      foodType,
      'quantity':  quantity,
      'consumed':  0.0,
      'price':     price,
      if (createdFeed != null) 'backendId': createdFeed['id'],
    };
    final updatedLot = _calc.addFood(lot, foodEntry);
    await _pouletRepo.updateLotByNom(updatedLot);
    return updatedLot;
  }
}
