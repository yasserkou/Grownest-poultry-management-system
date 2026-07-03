import '../entities/settings_entity.dart';

// ============================================================
// SETTINGS REPOSITORY — Abstract interface (Domain layer)
// Returns SettingsEntity — domain objects only.
// Implementation detail (DS + Mapper) stays in data layer.
// ============================================================

abstract class SettingsRepository {
  /// Load all settings as a domain entity
  SettingsEntity getSettings();

  /// Save individual settings fields
  Future<void> saveAutoBackup(bool value);
  Future<void> saveLang(String value);
  Future<void> savePushNotif(bool value);
  Future<void> saveEmailNotif(bool value);
  Future<void> saveLocation(bool value);
  Future<void> saveAnalytics(bool value);
}
