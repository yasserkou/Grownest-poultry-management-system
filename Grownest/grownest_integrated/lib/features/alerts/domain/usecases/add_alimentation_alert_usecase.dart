import '../../../../core/base/base_usecase.dart';
import '../entities/alert.dart';
import '../repositories/alerts_repository.dart';

class AddAlimentationAlertParams {
  final String lot;
  final String food;
  final double quantity;
  final String date;

  const AddAlimentationAlertParams({
    required this.lot,
    required this.food,
    required this.quantity,
    required this.date,
  });
}

class AddAlimentationAlertUseCase
    implements UseCase<AlertEntity, AddAlimentationAlertParams> {
  final AlertsRepository _repository;
  const AddAlimentationAlertUseCase(this._repository);

  @override
  Future<AlertEntity> call(AddAlimentationAlertParams params) =>
      _repository.addAlimentationAlert(
        lot:      params.lot,
        food:     params.food,
        quantity: params.quantity,
        date:     params.date,
      );
}
