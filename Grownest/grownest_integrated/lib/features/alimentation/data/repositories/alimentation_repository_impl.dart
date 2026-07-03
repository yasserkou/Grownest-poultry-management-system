import '../../domain/entities/food.dart';
import '../../domain/repositories/alimentation_repository.dart';
import '../datasources/alimentation_local_ds.dart';

class AlimentationRepositoryImpl implements AlimentationRepository {
  final AlimentationLocalDataSource _ds;
  const AlimentationRepositoryImpl(this._ds);

  @override
  Future<List<FoodEntity>> getFoodsForLot(String lotNom) async {
    // Foods are stored inside lot maps — accessed via PouletLocalDataSource.
    // This implementation is intentionally minimal:
    // actual reads happen through PouletRepository.getLots().
    return [];
  }

  @override
  Future<void> addFoodToLot(String lotNom, FoodEntity food) async {
    // Delegated to PouletRepository.updateLotByNom in the notifier.
  }

  @override
  Future<void> updateFoodInLot(String lotNom, FoodEntity food) async {
    // Delegated to PouletRepository.updateLotByNom in the notifier.
  }

  @override
  Future<void> removeFoodFromLot(String lotNom, String foodType) async {
    // Delegated to PouletRepository.updateLotByNom in the notifier.
  }
}
