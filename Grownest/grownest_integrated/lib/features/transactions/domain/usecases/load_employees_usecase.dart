import '../repositories/employees_repository.dart';

class LoadEmployeesUseCase {
  final EmployeesRepository _repo;
  const LoadEmployeesUseCase(this._repo);

  Future<List<Map<String, dynamic>>> call() => _repo.getEmployees();
}
