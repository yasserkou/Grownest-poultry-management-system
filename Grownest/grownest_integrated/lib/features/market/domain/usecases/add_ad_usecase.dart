import '../repositories/market_repository.dart';

class AddAdUseCase {
  final MarketRepository _repo;
  const AddAdUseCase(this._repo);

  Future<void> call(Map<String, dynamic> ad) => _repo.addAd(ad);
}
