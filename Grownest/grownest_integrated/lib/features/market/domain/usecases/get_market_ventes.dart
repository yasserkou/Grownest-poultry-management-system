import '../repositories/market_repository.dart';

class GetMarketVentesUseCase {
  final MarketRepository _repository;
  const GetMarketVentesUseCase(this._repository);

  Future<List<Map<String, dynamic>>> call(String userType) =>
      _repository.getAds(userType);
}
