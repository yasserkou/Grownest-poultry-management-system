import '../../../../shared/services/local_storage_service.dart';
import '../models/settings_model.dart';

// ============================================================
// SETTINGS LOCAL DATA SOURCE
// Reads raw values from storage and returns SettingsModel.
// Writes individual fields from domain values.
// No Entity knowledge here — that belongs to the Mapper.
// ============================================================

class SettingsLocalDataSource {
  final LocalStorageService _storage;
  const SettingsLocalDataSource(this._storage);

  // ── Storage keys ─────────────────────────────────────────
  static const _keyAutoBackup = 'autoBackup';
  static const _keyLang       = 'lang';
  static const _keyPushNotif  = 'pushNotif';
  static const _keyEmailNotif = 'emailNotif';
  static const _keyLocation   = 'location';
  static const _keyAnalytics  = 'analytics';

  // ── Load all settings → returns SettingsModel ────────────
  SettingsModel loadAll() => SettingsModel(
        autoBackup: _storage.getBool(_keyAutoBackup) ?? true,
        language:   _storage.getString(_keyLang)     ?? 'en',
        pushNotif:  _storage.getBool(_keyPushNotif)  ?? true,
        emailNotif: _storage.getBool(_keyEmailNotif) ?? false,
        location:   _storage.getBool(_keyLocation)   ?? true,
        analytics:  _storage.getBool(_keyAnalytics)  ?? false,
      );

  // ── Save individual fields ────────────────────────────────
  Future<void> saveAutoBackup(bool v) =>
      _storage.setBool(_keyAutoBackup, v);

  Future<void> saveLang(String v) =>
      _storage.setString(_keyLang, v);

  Future<void> savePushNotif(bool v) =>
      _storage.setBool(_keyPushNotif, v);

  Future<void> saveEmailNotif(bool v) =>
      _storage.setBool(_keyEmailNotif, v);

  Future<void> saveLocation(bool v) =>
      _storage.setBool(_keyLocation, v);

  Future<void> saveAnalytics(bool v) =>
      _storage.setBool(_keyAnalytics, v);
}
