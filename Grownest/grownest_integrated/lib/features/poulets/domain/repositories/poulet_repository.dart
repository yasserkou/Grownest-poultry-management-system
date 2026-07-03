abstract class PouletRepository {
  Future<List<Map<String, dynamic>>> getLots();
  Future<Map<String, dynamic>> addLot(Map<String, dynamic> lot);
  Future<void> removeLot(int index);
  Future<void> removeLotByHangarId(String hangarId);
  Future<void> saveLots();
  Future<void> updateLotByNom(Map<String, dynamic> updatedLot);
  void resetForNewUser();
}
