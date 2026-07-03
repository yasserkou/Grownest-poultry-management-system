import '../repositories/employees_repository.dart';

class ResetSalaryUseCase {
  final EmployeesRepository _repo;
  const ResetSalaryUseCase(this._repo);

  Future<({Map<String, dynamic> employee, double totalAmount})> call(int index) =>
      _repo.resetSalary(index);
}
