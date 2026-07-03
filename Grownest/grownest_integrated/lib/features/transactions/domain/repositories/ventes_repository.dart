abstract class VentesRepository {
  Future<List<Map<String, dynamic>>> getVentes();
  Future<void> addVente(Map<String, dynamic> vente);
  Future<void> removeVente(int index);
  Future<void> resetForUser();
}
