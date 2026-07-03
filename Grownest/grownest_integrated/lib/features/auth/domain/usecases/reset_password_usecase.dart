import '../repositories/auth_repository.dart';

class ResetPasswordParams {
  final String userId;
  final String newPassword;
  const ResetPasswordParams({
    required this.userId,
    required this.newPassword,
  });
}

class ResetPasswordUseCase {
  final AuthRepository _repository;
  const ResetPasswordUseCase(this._repository);

  Future<void> call(ResetPasswordParams params) =>
      _repository.resetPassword(params.userId, params.newPassword);
}
