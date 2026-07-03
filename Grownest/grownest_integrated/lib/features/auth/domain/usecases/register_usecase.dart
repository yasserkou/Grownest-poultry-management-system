import '../../../../core/base/base_usecase.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase implements UseCase<bool, Map<String, dynamic>> {
  final AuthRepository _repository;
  const RegisterUseCase(this._repository);

  @override
  Future<bool> call(Map<String, dynamic> params) {
    return _repository.register(params);
  }
}
