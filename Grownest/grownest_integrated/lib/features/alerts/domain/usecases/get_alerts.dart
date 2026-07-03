import '../entities/alert.dart';
import '../repositories/alerts_repository.dart';

// ============================================================
// GET ALERTS USE CASE
// call() — no params
// Entity: AlertEntity defined in alert.dart
// ============================================================
class GetAlertsUseCase {
  final AlertsRepository _repository;
  const GetAlertsUseCase(this._repository);

  Future<List<AlertEntity>> call() => _repository.getAlerts();
}
