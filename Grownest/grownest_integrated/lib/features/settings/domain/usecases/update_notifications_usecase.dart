import '../repositories/settings_repository.dart';

// ============================================================
// UPDATE NOTIFICATIONS USE CASE
// Saves push + email notification preferences together.
// ============================================================

class UpdateNotificationsUseCase {
  final SettingsRepository _repository;
  const UpdateNotificationsUseCase(this._repository);

  Future<void> call({required bool pushNotif, required bool emailNotif}) async {
    await _repository.savePushNotif(pushNotif);
    await _repository.saveEmailNotif(emailNotif);
  }
}
