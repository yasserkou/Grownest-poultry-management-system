// ============================================================
// SETTINGS MODEL — Data layer representation
// Raw values from storage. No domain logic.
// ============================================================

class SettingsModel {
  final bool   autoBackup;
  final String language;
  final bool   pushNotif;
  final bool   emailNotif;
  final bool   location;
  final bool   analytics;

  const SettingsModel({
    required this.autoBackup,
    required this.language,
    required this.pushNotif,
    required this.emailNotif,
    required this.location,
    required this.analytics,
  });
}
