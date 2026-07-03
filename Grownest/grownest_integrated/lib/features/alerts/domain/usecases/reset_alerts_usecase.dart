import '../repositories/alerts_repository.dart';

/// Infrastructure operation: تنظيف state عند تغيير المستخدم
/// لا يرث UseCase لأنه void/sync — لكن يُعزل الوصول للـ Repository
class ResetAlertsUseCase {
  final AlertsRepository _repository;
  const ResetAlertsUseCase(this._repository);

  void call() => _repository.resetForNewUser();
}
