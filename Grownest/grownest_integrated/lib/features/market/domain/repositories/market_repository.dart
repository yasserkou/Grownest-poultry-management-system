abstract class MarketRepository {
  Future<List<Map<String, dynamic>>> getAds(String userType);
  Future<void> addAd(Map<String, dynamic> ad);
  Future<void> updateAd(String id, Map<String, dynamic> updated);
  Future<void> removeAdById(String id);
  Future<void> toggleFavoriteById(String id);
  Future<void> init();
}
