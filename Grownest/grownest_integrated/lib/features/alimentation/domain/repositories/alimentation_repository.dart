import '../entities/food.dart';

abstract class AlimentationRepository {
  Future<List<FoodEntity>> getFoodsForLot(String lotNom);
  Future<void> addFoodToLot(String lotNom, FoodEntity food);
  Future<void> updateFoodInLot(String lotNom, FoodEntity food);
  Future<void> removeFoodFromLot(String lotNom, String foodType);
}
