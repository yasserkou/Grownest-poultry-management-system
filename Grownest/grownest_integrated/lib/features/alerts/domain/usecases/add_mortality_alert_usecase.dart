import '../../../../core/base/base_usecase.dart';
import '../entities/alert.dart';
import '../repositories/alerts_repository.dart';

class AddMortalityAlertParams {
  final String lot;
  final String reason;
  final int    number;
  final String date;

  const AddMortalityAlertParams({
    required this.lot,
    required this.reason,
    required this.number,
    required this.date,
  });
}

class AddMortalityAlertUseCase
    implements UseCase<AlertEntity, AddMortalityAlertParams> {
  final AlertsRepository _repository;
  const AddMortalityAlertUseCase(this._repository);

  @override
  Future<AlertEntity> call(AddMortalityAlertParams params) =>
      _repository.addMortalityAlert(
        lot:    params.lot,
        reason: params.reason,
        number: params.number,
        date:   params.date,
      );
}
