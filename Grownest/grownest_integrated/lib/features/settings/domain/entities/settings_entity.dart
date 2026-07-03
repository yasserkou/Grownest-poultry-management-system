// ============================================================
// SETTINGS ENTITY — Domain layer pure object
// No Flutter imports. No Map. No storage logic.
// ============================================================

class SettingsEntity {
  final bool   autoBackup;
  final String language;
  final bool   pushNotif;
  final bool   emailNotif;
  final bool   location;
  final bool   analytics;

  const SettingsEntity({
    this.autoBackup = true,
    this.language   = 'en',
    this.pushNotif  = true,
    this.emailNotif = false,
    this.location   = true,
    this.analytics  = false,
  });

  SettingsEntity copyWith({
    bool?   autoBackup,
    String? language,
    bool?   pushNotif,
    bool?   emailNotif,
    bool?   location,
    bool?   analytics,
  }) =>
      SettingsEntity(
        autoBackup:  autoBackup  ?? this.autoBackup,
        language:    language    ?? this.language,
        pushNotif:   pushNotif   ?? this.pushNotif,
        emailNotif:  emailNotif  ?? this.emailNotif,
        location:    location    ?? this.location,
        analytics:   analytics   ?? this.analytics,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SettingsEntity &&
          autoBackup  == other.autoBackup  &&
          language    == other.language    &&
          pushNotif   == other.pushNotif   &&
          emailNotif  == other.emailNotif  &&
          location    == other.location    &&
          analytics   == other.analytics;

  @override
  int get hashCode => Object.hash(
        autoBackup, language, pushNotif, emailNotif, location, analytics);
}
