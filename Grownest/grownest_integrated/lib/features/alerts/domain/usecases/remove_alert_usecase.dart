import '../../../../core/base/base_usecase.dart';
import '../repositories/alerts_repository.dart';

class RemoveAlertParams {
  final int index;
  const RemoveAlertParams(this.index);
}

class RemoveAlertUseCase implements UseCase<void, RemoveAlertParams> {
  final AlertsRepository _repository;
  const RemoveAlertUseCase(this._repository);

  @override
  Future<void> call(RemoveAlertParams params) =>
      _repository.removeAt(params.index);
}
