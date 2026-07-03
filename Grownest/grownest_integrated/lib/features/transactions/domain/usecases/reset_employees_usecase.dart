import '../repositories/employees_repository.dart';

class ResetEmployeesUseCase {
  final EmployeesRepository _repo;
  const ResetEmployeesUseCase(this._repo);

  Future<void> call() async => _repo.resetForNewUser();
}
