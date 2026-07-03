import '../repositories/hangar_repository.dart';

class ResetHangarUseCase {
  final HangarRepository _repo;
  const ResetHangarUseCase(this._repo);

  Future<void> call() async => _repo.resetForNewUser();
}
