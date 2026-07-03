import '../repositories/employees_repository.dart';

class UndoSalaryUseCase {
  final EmployeesRepository _repo;
  const UndoSalaryUseCase(this._repo);

  Future<({Map<String, dynamic> employee, double undoneAmount})> call(int index) =>
      _repo.undoSalary(index);
}
