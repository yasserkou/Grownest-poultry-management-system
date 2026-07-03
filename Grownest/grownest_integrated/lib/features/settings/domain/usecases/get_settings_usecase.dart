import '../entities/settings_entity.dart';
import '../repositories/settings_repository.dart';

// ============================================================
// GET SETTINGS USE CASE
// Reads current settings from repository → returns Entity.
// Pure — no side effects.
// ============================================================

class GetSettingsUseCase {
  final SettingsRepository _repository;
  const GetSettingsUseCase(this._repository);

  /// Returns the full settings entity from storage
  SettingsEntity call() => _repository.getSettings();
}
