import '../repositories/market_repository.dart';

class UpdateAdParams {
  final String                 id;
  final Map<String, dynamic>   data;
  const UpdateAdParams({required this.id, required this.data});
}

class UpdateAdUseCase {
  final MarketRepository _repo;
  const UpdateAdUseCase(this._repo);

  Future<void> call(UpdateAdParams params) =>
      _repo.updateAd(params.id, params.data);
}
