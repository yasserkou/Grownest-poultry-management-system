import '../repositories/employees_repository.dart';

class AddEmployeeParams {
  final String nom;
  final String prenom;
  final String metier;
  const AddEmployeeParams({
    required this.nom,
    required this.prenom,
    required this.metier,
  });
}

class AddEmployeeUseCase {
  final EmployeesRepository _repo;
  const AddEmployeeUseCase(this._repo);

  Future<Map<String, dynamic>> call(AddEmployeeParams params) =>
      _repo.addEmployee(
        nom:    params.nom,
        prenom: params.prenom,
        metier: params.metier,
      );
}
