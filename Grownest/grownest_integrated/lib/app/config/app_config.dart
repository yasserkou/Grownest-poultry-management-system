import '../env/env.dart';
import '../env/dev_env.dart';

class AppConfig {
  AppConfig._();

  static Env _env = const DevEnv();

  static void setEnv(Env env) => _env = env;

  static String get baseUrl => _env.baseUrl;
  static bool get enableLogs => _env.enableLogs;
  static String get envName => _env.name;
}
