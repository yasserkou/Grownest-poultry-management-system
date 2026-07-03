import 'env.dart';

class ProdEnv implements Env {
  const ProdEnv();

  @override
  String get baseUrl => 'https://api.grownest.app/v1';

  @override
  bool get enableLogs => false;

  @override
  String get name => 'production';
}
