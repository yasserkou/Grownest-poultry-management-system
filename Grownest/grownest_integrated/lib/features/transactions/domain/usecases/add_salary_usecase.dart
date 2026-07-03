import '../repositories/employees_repository.dart';

class AddSalaryParams {
  final int    index;
  final double montant;
  const AddSalaryParams({required this.index, required this.montant});
}

class AddSalaryUseCase {
  final EmployeesRepository _repo;
  const AddSalaryUseCase(this._repo);

  Future<Map<String, dynamic>> call(AddSalaryParams params) =>
      _repo.addSalary(params.index, params.montant);
}
