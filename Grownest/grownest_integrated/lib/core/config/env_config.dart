/// ─────────────────────────────────────────────────────────────
/// EnvConfig — إعدادات URL حسب البيئة
/// ─────────────────────────────────────────────────────────────
///
/// كيفية الاستخدام:
///   • Android Emulator  → AndroidEmulatorEnv (10.0.2.2:8000) ← الافتراضي
///   • جهاز حقيقي       → PhysicalDeviceEnv  (IP الشبكة)
///   • Production        → ProductionEnv       (domain حقيقي)
///
/// لتغيير البيئة: غيّر قيمة kEnvConfig في نهاية الملف.
abstract class EnvConfig {
  String get baseUrl;
  String get name;
  bool   get enableLogs;
}

/// Android Emulator — 10.0.2.2 = localhost على الجهاز المضيف
class AndroidEmulatorEnv implements EnvConfig {
  const AndroidEmulatorEnv();
  @override String get baseUrl    => 'http://10.0.2.2:8000';
  @override String get name       => 'emulator';
  @override bool   get enableLogs => true;
}

/// جهاز Android حقيقي على نفس الشبكة المحلية
/// غيّر IP حسب عنوان الجهاز المضيف في الشبكة
class PhysicalDeviceEnv implements EnvConfig {
  const PhysicalDeviceEnv();
  @override String get baseUrl    => 'http://192.168.1.100:8000'; // ← غيّر هذا
  @override String get name       => 'device';
  @override bool   get enableLogs => true;
}

/// Production
class ProductionEnv implements EnvConfig {
  const ProductionEnv();
  @override String get baseUrl    => 'https://api.grownest.app';
  @override String get name       => 'production';
  @override bool   get enableLogs => false;
}
class WebEnv implements EnvConfig {
  const WebEnv();

  @override
  String get baseUrl => 'http://localhost:8000';

  @override
  String get name => 'web';

  @override
  bool get enableLogs => true;
}
/// ── الإعداد الافتراضي ─────────────────────────────────────
const EnvConfig kEnvConfig = WebEnv();
