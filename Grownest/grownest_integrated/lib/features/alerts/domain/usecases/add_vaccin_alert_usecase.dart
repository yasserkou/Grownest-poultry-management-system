import '../entities/alert.dart';
import '../repositories/alerts_repository.dart';

class AddVaccinAlertParams {
  final String lot;
  final String vaccinName;
  final int    scheduledDay;
  final String date;
  const AddVaccinAlertParams({
    required this.lot,
    required this.vaccinName,
    required this.scheduledDay,
    required this.date,
  });
}

class AddVaccinAlertUseCase {
  final AlertsRepository _repo;
  const AddVaccinAlertUseCase(this._repo);

  Future<AlertEntity> call(AddVaccinAlertParams p) async {
    final alert = AlertEntity(
      id:           'vaccin_${p.lot}_${p.scheduledDay}_${DateTime.now().millisecondsSinceEpoch}',
      type:         'vaccin',
      lot:          p.lot,
      vaccinName:   p.vaccinName,
      scheduledDay: p.scheduledDay,
      reason:       'Vaccin effectué: ${p.vaccinName} (Jour ${p.scheduledDay})',
      date:         p.date,
    );
    await _repo.addAlert(alert);
    return alert;
  }
}
