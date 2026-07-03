class CacheKeys {
  CacheKeys._();

  static String poulets(String userId) => 'cache_poulets_$userId';
  static String alerts(String userId) => 'cache_alerts_$userId';
  static String ventes(String userId) => 'cache_ventes_$userId';
  static String market(String userId) => 'cache_market_$userId';
}
