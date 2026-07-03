import '../repositories/market_repository.dart';

class RemoveAdUseCase {
  final MarketRepository _repo;
  const RemoveAdUseCase(this._repo);

  Future<void> call(String id) => _repo.removeAdById(id);
}
