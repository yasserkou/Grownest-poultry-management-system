import '../../../../shared/services/auth_service.dart';

class VerifyResetCodeUseCase {
  final AuthService _auth;
  const VerifyResetCodeUseCase(this._auth);
  Future<bool> call(String userId, String enteredCode) =>
      _auth.verifyResetCode(userId, enteredCode);
}
