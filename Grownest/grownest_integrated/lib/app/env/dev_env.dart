import 'env.dart';

class DevEnv implements Env {
  const DevEnv();

  @override
  String get baseUrl => 'https://dev-api.grownest.app/v1';

  @override
  bool get enableLogs => true;

  @override
  String get name => 'development';
}
