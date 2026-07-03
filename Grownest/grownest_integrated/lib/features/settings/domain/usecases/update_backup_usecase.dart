import '../repositories/settings_repository.dart';

// ============================================================
// UPDATE BACKUP USE CASE
// Saves autoBackup preference.
// ============================================================

class UpdateBackupUseCase {
  final SettingsRepository _repository;
  const UpdateBackupUseCase(this._repository);

  Future<void> call(bool autoBackup) =>
      _repository.saveAutoBackup(autoBackup);
}
