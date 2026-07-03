abstract class EmployeesRepository {
  Future<List<Map<String, dynamic>>> getEmployees();
  Future<Map<String, dynamic>> addEmployee({
    required String nom,
    required String prenom,
    required String metier,
  });
  Future<void> removeAtIndexes(List<int> sortedDesc);
  Future<Map<String, dynamic>> addSalary(int index, double montant);
  Future<({Map<String, dynamic> employee, double undoneAmount})> undoSalary(int index);
  Future<({Map<String, dynamic> employee, double totalAmount})> resetSalary(int index);
  void resetForNewUser();
}
