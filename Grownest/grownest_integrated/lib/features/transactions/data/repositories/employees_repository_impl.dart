import 'package:flutter/foundation.dart';
import '../../domain/repositories/employees_repository.dart';
import '../datasources/employees_local_ds.dart';
import '../datasources/employees_remote_ds.dart';

/// ─────────────────────────────────────────────────────────────
/// EmployeesRepositoryImpl — Remote-first
/// Backend: /api/finance/employees/
/// { id, nom, prenom, metier, history, total_paid, created_at }
/// ─────────────────────────────────────────────────────────────
class EmployeesRepositoryImpl implements EmployeesRepository {
  final EmployeesLocalDataSource  _local;
  final EmployeesRemoteDataSource _remote;

  const EmployeesRepositoryImpl(this._local, this._remote);

  static String _normName(String v) {
    final t = v.trim();
    return t.isEmpty ? 'Inconnu' : t;
  }
  static String _norm(String v) => v.trim();

  // ── GET ──────────────────────────────────────────────────────
  @override
  Future<List<Map<String, dynamic>>> getEmployees() async {
    try {
      final list = await _remote.getEmployees();
      final normalized = list.map(_normalizeEmployee).toList();
      await _local.replaceAll(normalized);
      return normalized;
    } catch (e) {
      debugPrint('EmployeesRepo.getEmployees remote failed, using local: $e');
      await _local.loadEmployees();
      return List<Map<String, dynamic>>.from(_local.employees);
    }
  }

  // ── ADD ──────────────────────────────────────────────────────
  @override
  Future<Map<String, dynamic>> addEmployee({
    required String nom,
    required String prenom,
    required String metier,
  }) async {
    final nNom    = _normName(nom);
    final nPrenom = _normName(prenom);
    final nMetier = _norm(metier).isEmpty ? 'Non défini' : _norm(metier);

    try {
      final created = await _remote.createEmployee({
        'nom':    nNom,
        'prenom': nPrenom,
        'metier': nMetier,
      });
      final normalized = _normalizeEmployee(created);
      await _local.addEmployee(normalized);
      return normalized;
    } catch (e) {
      debugPrint('EmployeesRepo.addEmployee remote failed, saving locally: $e');
      final newEmp = {
        'id':           DateTime.now().millisecondsSinceEpoch.toString(),
        'nom':          nNom,
        'prenom':       nPrenom,
        'metier':       nMetier,
        'history':      <Map<String, dynamic>>[],
        'historyStack': <dynamic>[],
      };
      await _local.addEmployee(newEmp);
      return newEmp;
    }
  }

  // ── REMOVE ───────────────────────────────────────────────────
  @override
  Future<void> removeAtIndexes(List<int> sortedDesc) async {
    await _local.loadEmployees();
    for (final i in sortedDesc) {
      final backendId = (_local.employees[i]['id'] as num?)?.toInt();
      try {
        if (backendId != null) await _remote.deleteEmployee(backendId);
      } catch (e) {
        debugPrint('EmployeesRepo.removeAtIndexes remote failed at $i: $e');
      }
      await _local.removeAt(i);
    }
  }

  // ── ADD SALARY ───────────────────────────────────────────────
  @override
  Future<Map<String, dynamic>> addSalary(int index, double montant) async {
    await _local.loadEmployees();
    if (index < 0 || index >= _local.employees.length) {
      throw RangeError('Index $index hors limites');
    }
    final emp       = Map<String, dynamic>.from(_local.employees[index]);
    final backendId = (emp['id'] as num?)?.toInt();

    try {
      if (backendId != null) {
        final date = DateTime.now().toString().substring(0, 10);
        final res  = await _remote.addSalary(backendId, montant, date: date);
        // Sync history from backend response
        if (res['history'] is List) emp['history'] = res['history'];
      }
    } catch (e) {
      debugPrint('EmployeesRepo.addSalary remote failed, writing locally: $e');
    }

    // Always update locally
    emp['history']      ??= <Map<String, dynamic>>[];
    emp['historyStack'] ??= <dynamic>[];
    (emp['historyStack'] as List).add(
      List<Map<String, dynamic>>.from(
          (emp['history'] as List).map((e) => Map<String, dynamic>.from(e))),
    );
    final already = (emp['history'] as List).any(
        (h) => (h['montant'] as num?)?.toDouble() == montant &&
            (h['date'] ?? '').toString().startsWith(DateTime.now().toString().substring(0, 10)));
    if (!already) {
      (emp['history'] as List).add({
        'date':    DateTime.now().toIso8601String(),
        'montant': montant,
      });
    }

    await _local.updateEmployeeAt(index, emp);
    return Map<String, dynamic>.from(emp);
  }

  // ── UNDO SALARY ──────────────────────────────────────────────
  @override
  Future<({Map<String, dynamic> employee, double undoneAmount})>
      undoSalary(int index) async {
    await _local.loadEmployees();
    if (index < 0 || index >= _local.employees.length) {
      throw RangeError('Index $index hors limites');
    }
    final emp       = Map<String, dynamic>.from(_local.employees[index]);
    final backendId = (emp['id'] as num?)?.toInt();
    double undoneAmount = 0;

    try {
      if (backendId != null) {
        final res = await _remote.undoSalary(backendId);
        undoneAmount = _d(res['undone_amount'] ?? 0);
        if (res['history'] is List) emp['history'] = res['history'];
      }
    } catch (e) {
      debugPrint('EmployeesRepo.undoSalary remote failed, writing locally: $e');
    }

    emp['history']      ??= <Map<String, dynamic>>[];
    emp['historyStack'] ??= <dynamic>[];
    final stack = emp['historyStack'] as List;
    if (stack.isNotEmpty && undoneAmount == 0) {
      final hist = emp['history'] as List;
      if (hist.isNotEmpty) {
        undoneAmount = _d(hist.last['montant'] ?? 0);
      }
      emp['history'] = List<Map<String, dynamic>>.from(stack.removeLast());
      emp['historyStack'] = stack;
    }

    await _local.updateEmployeeAt(index, emp);
    return (employee: Map<String, dynamic>.from(emp), undoneAmount: undoneAmount);
  }

  // ── RESET SALARY ─────────────────────────────────────────────
  @override
  Future<({Map<String, dynamic> employee, double totalAmount})>
      resetSalary(int index) async {
    await _local.loadEmployees();
    if (index < 0 || index >= _local.employees.length) {
      throw RangeError('Index $index hors limites');
    }
    final emp       = Map<String, dynamic>.from(_local.employees[index]);
    final backendId = (emp['id'] as num?)?.toInt();
    double total = 0;

    try {
      if (backendId != null) {
        final res = await _remote.undoSalary(backendId); // reset via undo all
        total = _d(res['total_cleared'] ?? 0);
      }
    } catch (e) {
      debugPrint('EmployeesRepo.resetSalary remote failed: $e');
    }

    final hist = List.from(emp['history'] as List? ?? []);
    if (total == 0) {
      total = hist.fold(0.0, (s, h) => s + _d(h['montant']));
    }
    emp['history']      = <Map<String, dynamic>>[];
    emp['historyStack'] = <dynamic>[];

    await _local.updateEmployeeAt(index, emp);
    return (employee: Map<String, dynamic>.from(emp), totalAmount: total);
  }

  @override
  void resetForNewUser() => _local.resetForNewUser();

  // ── Normalize backend employee ────────────────────────────────
  Map<String, dynamic> _normalizeEmployee(Map<String, dynamic> e) => {
    ...e,
    'history':      e['history'] is List
        ? (e['history'] as List)
            .map((h) => Map<String, dynamic>.from(h as Map))
            .toList()
        : <Map<String, dynamic>>[],
    'historyStack': <dynamic>[],
    'total_paid':   _d(e['total_paid']),
  };

  double _d(dynamic v) {
    if (v == null) return 0.0;
    if (v is num)  return v.toDouble();
    if (v is String) return double.tryParse(v) ?? 0.0;
    return 0.0;
  }
}
