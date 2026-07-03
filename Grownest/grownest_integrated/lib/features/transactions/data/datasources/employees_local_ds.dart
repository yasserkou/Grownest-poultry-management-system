import 'package:flutter/foundation.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../shared/services/auth_service.dart';
import '../../../../shared/services/local_storage_service.dart';

// ============================================================
// EMPLOYEES LOCAL DATA SOURCE — Pure storage layer
// ✅ No FinanceLocalDataSource coupling
// ✅ addSalary() returns the amount — Repository handles Finance
// ============================================================

class EmployeesLocalDataSource {
  final AuthService         _authService;
  final LocalStorageService _storage;

  EmployeesLocalDataSource(this._authService, this._storage);

  final List<Map<String, dynamic>> _employees = [];
  List<Map<String, dynamic>> get employees => List.unmodifiable(_employees);

  bool    _isLoaded    = false;
  String? _lastUserId;

  String _getKey(String userId) => StorageKeys.employees(userId);

  Future<void> loadEmployees() async {
    final userId = _authService.getCurrentUserId() ?? 'guest';
    if (_lastUserId != userId) {
      _lastUserId = userId;
      _isLoaded   = false;
      _employees.clear();
    }
    if (_isLoaded) return;
    try {
      final data = _storage.getList(_getKey(userId));
      _employees..clear()..addAll(data!);
      _isLoaded = true;
    } catch (e) {
      debugPrint('loadEmployees error: $e');
      _employees.clear();
      _isLoaded = true;
    }
  }

  Future<void> _save() async {
    final userId = _authService.getCurrentUserId() ?? 'guest';
    await _storage.setList(_getKey(userId), _employees);
  }

  Future<void> save() => _save();

  Future<void> addEmployee(Map<String, dynamic> employee) async {
    if (!_isLoaded) await loadEmployees();
    _employees.add({
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      ...employee,
      'history':      employee['history']      ?? [],
      'historyStack': employee['historyStack'] ?? [],
    });
    await _save();
  }

  Future<void> removeAt(int index) async {
    if (!_isLoaded) await loadEmployees();
    if (index < 0 || index >= _employees.length) return;
    _employees.removeAt(index);
    await _save();
  }

  Future<void> updateEmployeeAt(int index, Map<String, dynamic> emp) async {
    if (!_isLoaded) await loadEmployees();
    if (index < 0 || index >= _employees.length) return;
    _employees[index] = emp;
    await _save();
  }

  // ✅ Returns the salary amount — EmployeesRepository calls FinanceRepository
  Future<double> addSalary(int index, double amount) async {
    if (!_isLoaded) await loadEmployees();
    if (index < 0 || index >= _employees.length) return 0;
    final emp = _employees[index];
    emp['history']      ??= [];
    emp['historyStack'] ??= [];
    (emp['historyStack'] as List).add(
      List<Map<String, dynamic>>.from(
        (emp['history'] as List).map((e) => Map<String, dynamic>.from(e))),
    );
    (emp['history'] as List).add({
      'date':    DateTime.now().toIso8601String(),
      'montant': amount,
    });
    await _save();
    return amount; // ✅ Repository handles Finance
  }

  // ✅ Returns the undone amount — EmployeesRepository calls FinanceRepository
  Future<double> undoSalary(int index) async {
    if (!_isLoaded) await loadEmployees();
    if (index < 0 || index >= _employees.length) return 0;
    final emp   = _employees[index];
    emp['history']      ??= [];
    emp['historyStack'] ??= [];
    final stack = emp['historyStack'] as List;
    if (stack.isEmpty) return 0;
    double lastAmount = 0;
    final hist = emp['history'] as List;
    if (hist.isNotEmpty) {
      lastAmount = (hist.last['montant'] as num).toDouble();
    }
    emp['history'] = List<Map<String, dynamic>>.from(stack.removeLast());
    await _save();
    return lastAmount; // ✅ Repository handles Finance
  }

  // ✅ Returns total reset amount — EmployeesRepository calls FinanceRepository
  Future<double> resetSalary(int index) async {
    if (!_isLoaded) await loadEmployees();
    if (index < 0 || index >= _employees.length) return 0;
    final emp = _employees[index];
    double total = 0;
    for (final h in List.from(emp['history'] as List? ?? [])) {
      total += (h['montant'] as num?)?.toDouble() ?? 0;
    }
    (emp['history']      as List).clear();
    (emp['historyStack'] as List).clear();
    await _save();
    return total; // ✅ Repository handles Finance
  }

  void resetForNewUser() {
    _isLoaded    = false;
    _lastUserId  = null;
    _employees.clear();
  }

  /// Called after login to flush any stale in-memory cache
  /// so the next loadEmployees() reads fresh data for the new user.
  void invalidateCache() {
    _isLoaded   = false;
    _lastUserId = null;
    _employees.clear();
  }

  Future<void> replaceAll(List<Map<String, dynamic>> items) async {
    _lastUserId ??= _authService.getCurrentUserId() ?? 'guest';
    _employees
      ..clear()
      ..addAll(items.map((e) => Map<String, dynamic>.from(e)));
    _isLoaded = true;
    await _save();
  }
}
