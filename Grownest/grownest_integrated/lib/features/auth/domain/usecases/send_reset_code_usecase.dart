import '../repositories/auth_repository.dart';

class SendResetCodeUseCase {
  final AuthRepository _repository;
  const SendResetCodeUseCase(this._repository);

  /// يُرجع null إذا لم يوجد حساب
  /// يُرجع { 'userId', 'code', 'contact', 'type' } عند النجاح
  Future<Map<String, dynamic>?> call(String input) =>
      _repository.sendResetCode(input.trim());
}
