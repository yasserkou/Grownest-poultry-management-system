import '../../../../core/base/base_usecase.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  final String input;
  final String password;
  const LoginParams({required this.input, required this.password});
}

class LoginUseCase implements UseCase<UserEntity?, LoginParams> {
  final AuthRepository _repository;
  const LoginUseCase(this._repository);

  @override
  Future<UserEntity?> call(LoginParams params) {
    return _repository.login(params.input.trim(), params.password.trim());
  }
}
