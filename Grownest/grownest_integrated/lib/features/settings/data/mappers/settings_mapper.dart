import '../models/settings_model.dart';
import '../../domain/entities/settings_entity.dart';

// ============================================================
// SETTINGS MAPPER — Converts Model ↔ Entity
// Pure static functions. No storage. No Flutter.
// ============================================================

class SettingsMapper {
  const SettingsMapper._();

  /// Model (data layer) → Entity (domain layer)
  static SettingsEntity toEntity(SettingsModel model) => SettingsEntity(
        autoBackup:  model.autoBackup,
        language:    model.language,
        pushNotif:   model.pushNotif,
        emailNotif:  model.emailNotif,
        location:    model.location,
        analytics:   model.analytics,
      );

  /// Entity (domain layer) → Model (data layer)
  static SettingsModel toModel(SettingsEntity entity) => SettingsModel(
        autoBackup:  entity.autoBackup,
        language:    entity.language,
        pushNotif:   entity.pushNotif,
        emailNotif:  entity.emailNotif,
        location:    entity.location,
        analytics:   entity.analytics,
      );
}
