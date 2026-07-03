import '../repositories/market_repository.dart';

class InitMarketUseCase {
  final MarketRepository _repo;
  const InitMarketUseCase(this._repo);

  Future<List<Map<String, dynamic>>> call(String userType) =>
      _repo.getAds(userType);
}
