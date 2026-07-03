abstract class HangarRepository {
  Future<List<Map<String, dynamic>>> getHangars();
  Future<Map<String, dynamic>> addHangar(String nom, int capacite);
  Future<void> removeHangar(String id);
  Future<void> renameHangar(String id, String newNom);
  Future<void> markFull(String id);
  Future<void> clearHangar(String id);
  void resetForNewUser();
}
