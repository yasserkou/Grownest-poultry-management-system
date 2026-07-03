import '../entities/alert.dart';

abstract class AlertsRepository {
  Future<List<AlertEntity>> getAlerts();

  Future<AlertEntity> addAlimentationAlert({
    required String lot,
    required String food,
    required double quantity,
    required String date,
  });

  Future<AlertEntity> addMortalityAlert({
    required String lot,
    required String reason,
    required int    number,
    required String date,
  });

  /// Generic — used for vaccin alerts (and any future type)
  Future<AlertEntity> addAlert(AlertEntity alert);

  Future<void> removeAt(int index);
  void resetForNewUser();
}
