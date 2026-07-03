import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';

/// ─────────────────────────────────────────────────────────────
/// EmployeesRemoteDataSource — /api/finance/employees/
/// ─────────────────────────────────────────────────────────────
/// Backend Employee: { id, nom, prenom, metier, history, total_paid, created_at }
class EmployeesRemoteDataSource {
  final ApiClient _api;
  const EmployeesRemoteDataSource(this._api);

  Future<List<Map<String, dynamic>>> getEmployees() async {
    final data = await _api.get(ApiConstants.employees);
    if (data is List) return data.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    return [];
  }

  Future<Map<String, dynamic>> createEmployee(Map<String, dynamic> body) async {
    final data = await _api.post(ApiConstants.employees, body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> deleteEmployee(int id) async {
    await _api.delete(ApiConstants.employee(id));
  }

  Future<Map<String, dynamic>> addSalary(int id, double amount, {String? date}) async {
    final body = <String, dynamic>{'amount': amount};
    if (date != null) body['date'] = date;
    final data = await _api.post(ApiConstants.employeeSalary(id), body: body);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> undoSalary(int id) async {
    final data = await _api.post(ApiConstants.employeeUndoSalary(id));
    return Map<String, dynamic>.from(data as Map);
  }
}
