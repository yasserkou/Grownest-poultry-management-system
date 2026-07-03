import '../../domain/entities/settings_entity.dart';
import '../../domain/repositories/settings_repository.dart';
import '../datasources/settings_local_ds.dart';
import '../mappers/settings_mapper.dart';

// ============================================================
// SETTINGS REPOSITORY IMPL
// Flow: DS → SettingsModel → SettingsMapper → SettingsEntity
// The only place where Mapper is called.
// ============================================================

class SettingsRepositoryImpl implements SettingsRepository {
  final SettingsLocalDataSource _ds;
  const SettingsRepositoryImpl(this._ds);

  /// DS returns SettingsModel → Mapper converts to SettingsEntity
  @override
  SettingsEntity getSettings() =>
      SettingsMapper.toEntity(_ds.loadAll());

  @override
  Future<void> saveAutoBackup(bool v)  => _ds.saveAutoBackup(v);

  @override
  Future<void> saveLang(String v)      => _ds.saveLang(v);

  @override
  Future<void> savePushNotif(bool v)   => _ds.savePushNotif(v);

  @override
  Future<void> saveEmailNotif(bool v)  => _ds.saveEmailNotif(v);

  @override
  Future<void> saveLocation(bool v)    => _ds.saveLocation(v);

  @override
  Future<void> saveAnalytics(bool v)   => _ds.saveAnalytics(v);
}
