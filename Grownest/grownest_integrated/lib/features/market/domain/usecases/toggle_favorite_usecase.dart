import '../repositories/market_repository.dart';

class ToggleFavoriteUseCase {
  final MarketRepository _repo;
  const ToggleFavoriteUseCase(this._repo);

  Future<void> call(String id) => _repo.toggleFavoriteById(id);
}
