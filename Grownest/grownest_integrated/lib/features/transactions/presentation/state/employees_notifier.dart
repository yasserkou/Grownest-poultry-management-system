import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../../../../core/base/optimistic_notifier.dart';
import '../../data/datasources/employees_local_ds.dart';
import '../../data/datasources/employees_remote_ds.dart';
import '../../data/repositories/employees_repository_impl.dart';
import '../../domain/entities/employee.dart';
import '../../domain/repositories/employees_repository.dart';
import '../../domain/usecases/add_employee_usecase.dart';
import '../../domain/usecases/add_salary_usecase.dart';
import '../../domain/usecases/load_employees_usecase.dart';
import '../../domain/usecases/remove_employees_usecase.dart';
import '../../domain/usecases/reset_employees_usecase.dart';
import '../../domain/usecases/reset_salary_usecase.dart';
import '../../domain/usecases/undo_salary_usecase.dart';
import 'finance_notifier.dart';

// ── Typed State ───────────────────────────────────────────────
class EmployeesState {
  final List<EmployeeEntity> employees;
  final bool isLoading;
  const EmployeesState({this.employees = const [], this.isLoading = false});
  EmployeesState copyWith({
    List<EmployeeEntity>? employees,
    bool? isLoading,
  }) =>
      EmployeesState(
        employees: employees ?? this.employees,
        isLoading: isLoading ?? this.isLoading,
      );
}

// ============================================================
// INFRASTRUCTURE PROVIDERS
// ============================================================

final employeesLocalDsProvider = Provider<EmployeesLocalDataSource>((ref) =>
    EmployeesLocalDataSource(
      ref.watch(authServiceProvider),
      ref.watch(localStorageProvider),
    ));

final employeesRemoteDsProvider = Provider<EmployeesRemoteDataSource>((ref) =>
    EmployeesRemoteDataSource(ref.watch(apiClientProvider)));

final employeesRepositoryProvider = Provider<EmployeesRepository>((ref) =>
    EmployeesRepositoryImpl(
      ref.watch(employeesLocalDsProvider),
      ref.watch(employeesRemoteDsProvider),
    ));

final loadEmployeesUseCaseProvider = Provider<LoadEmployeesUseCase>((ref) =>
    LoadEmployeesUseCase(ref.watch(employeesRepositoryProvider)));

final addEmployeeUseCaseProvider = Provider<AddEmployeeUseCase>((ref) =>
    AddEmployeeUseCase(ref.watch(employeesRepositoryProvider)));

final removeEmployeesUseCaseProvider = Provider<RemoveEmployeesUseCase>((ref) =>
    RemoveEmployeesUseCase(ref.watch(employeesRepositoryProvider)));

final addSalaryUseCaseProvider = Provider<AddSalaryUseCase>((ref) =>
    AddSalaryUseCase(ref.watch(employeesRepositoryProvider)));

final undoSalaryUseCaseProvider = Provider<UndoSalaryUseCase>((ref) =>
    UndoSalaryUseCase(ref.watch(employeesRepositoryProvider)));

final resetSalaryUseCaseProvider = Provider<ResetSalaryUseCase>((ref) =>
    ResetSalaryUseCase(ref.watch(employeesRepositoryProvider)));

final resetEmployeesUseCaseProvider = Provider<ResetEmployeesUseCase>((ref) =>
    ResetEmployeesUseCase(ref.watch(employeesRepositoryProvider)));

final employeesNotifierProvider =
    NotifierProvider<EmployeesNotifier, EmployeesState>(EmployeesNotifier.new);

// ============================================================
// EMPLOYEES NOTIFIER — BaseOptimisticNotifier
//
// Finance Flow الكامل:
//   EmployeesNotifier.addSalary()
//     → AddSalaryUseCase
//       → EmployeesRepository.addSalary()
//         → EmployeesLocalDataSource.updateEmployeeAt()
//         → FinanceRepository.addLoss()
//           → FinanceLocalDataSource.addLoss()
//
// بعد نجاح persist:
//   ref.invalidate(financeNotifierProvider)
//   → FinanceNotifier يُعيد بناء نفسه من DS تلقائياً
//
// ✅ persist() = UseCase فقط — بدون أي Riverpod operation
// ✅ ref.invalidate بعد optimisticUpdate — خارج persist()
// ✅ لا استدعاء لـ FinanceNotifier داخل Notifier
// ✅ لا Business Logic في Notifier
// ============================================================

class EmployeesNotifier extends BaseOptimisticNotifier<EmployeesState> {
  @override
  EmployeesState build() => const EmployeesState();

  static const _tagLoad        = 'EmployeesNotifier.load';
  static const _tagAdd         = 'EmployeesNotifier.add';
  static const _tagRemove      = 'EmployeesNotifier.remove';
  static const _tagAddSalary   = 'EmployeesNotifier.addSalary';
  static const _tagUndoSalary  = 'EmployeesNotifier.undoSalary';
  static const _tagResetSalary = 'EmployeesNotifier.resetSalary';

  // ── LOAD ─────────────────────────────────────────────────────
  Future<void> loadEmployees() async {
    if (state.isLoading || state.employees.isNotEmpty) return;
    state = state.copyWith(isLoading: true);
    List<Map<String, dynamic>> raw = [];
    await safeLoad(
      tag:    _tagLoad,
      load:   () async { raw = await ref.read(loadEmployeesUseCaseProvider).call(); },
      onDone: () => state = EmployeesState(
          employees: raw.map(EmployeeEntity.fromMap).toList()),
      onFail: (_) => state = state.copyWith(isLoading: false),
    );
  }

  Future<void> forceReload() async {
    state = state.copyWith(isLoading: true);
    List<Map<String, dynamic>> raw = [];
    await safeLoad(
      tag:    _tagLoad,
      load:   () async { raw = await ref.read(loadEmployeesUseCaseProvider).call(); },
      onDone: () => state = EmployeesState(
          employees: raw.map(EmployeeEntity.fromMap).toList()),
      onFail: (_) => state = state.copyWith(isLoading: false),
    );
  }

  // ── ADD EMPLOYEE — Two-phase optimistic ──────────────────────
  Future<void> addEmployee({
    required String nom,
    required String prenom,
    required String metier,
  }) async {
    final tempId  = 'temp_${DateTime.now().millisecondsSinceEpoch}';
    final tempEmp = EmployeeEntity(
        id: tempId, nom: nom, prenom: prenom, metier: metier);
    Map<String, dynamic>? realMap;

    final result = await optimisticUpdate(
      tag:        _tagAdd,
      optimistic: () => state = state.copyWith(
          employees: [...state.employees, tempEmp]),
      persist: () async {
        realMap = await ref
            .read(addEmployeeUseCaseProvider)
            .call(AddEmployeeParams(nom: nom, prenom: prenom, metier: metier));
      },
      rollback: (prev) => state = prev,
    );

    if (result is OptimisticSuccess && realMap != null) {
      final real = EmployeeEntity.fromMap(realMap!);
      state = state.copyWith(
          employees: state.employees
              .map((e) => e.id == tempId ? real : e)
              .toList());
    }
  }

  // ── REMOVE ───────────────────────────────────────────────────
  Future<void> removeAtIndexes(List<int> indexes) async {
    final sorted  = [...indexes]..sort((b, a) => a.compareTo(b));
    final newList = [...state.employees];
    for (final i in sorted) {
      if (i >= 0 && i < newList.length) newList.removeAt(i);
    }
    await optimisticUpdate(
      tag:        _tagRemove,
      optimistic: () => state = state.copyWith(employees: newList),
      persist:    () => ref.read(removeEmployeesUseCaseProvider).call(indexes),
      rollback:   (prev) => state = prev,
    );
  }

  // ── ADD SALARY ───────────────────────────────────────────────
  Future<void> addSalary(int index, double montant) async {
    if (index < 0 || index >= state.employees.length) return;
    final original  = state.employees[index];
    final newRecord = SalaryRecord(
        date: DateTime.now().toIso8601String(), montant: montant);
    final newStack  = [...original.historyStack, original.history];
    final optimisticEmp = original.copyWith(
        history:      [...original.history, newRecord],
        historyStack: newStack);
    final newList = [...state.employees];
    newList[index] = optimisticEmp;
    Map<String, dynamic>? realMap;

    final result = await optimisticUpdate(
      tag:        _tagAddSalary,
      guarded:    false,
      optimistic: () => state = state.copyWith(employees: newList),
      persist: () async {
        realMap = await ref
            .read(addSalaryUseCaseProvider)
            .call(AddSalaryParams(index: index, montant: montant));
      },
      rollback: (prev) => state = prev,
    );

    if (result is OptimisticSuccess) {
      if (realMap != null) {
        final real    = EmployeeEntity.fromMap(realMap!);
        final updated = [...state.employees];
        if (index < updated.length) updated[index] = real;
        state = state.copyWith(employees: updated);
      }
      ref.invalidate(financeNotifierProvider);
    }
  }

  // ── UNDO SALARY ──────────────────────────────────────────────
  Future<void> undoSalary(int index) async {
    if (index < 0 || index >= state.employees.length) return;
    final original = state.employees[index];
    if (original.historyStack.isEmpty) return;
    final prevHistory = original.historyStack.last;
    final newStack    = original.historyStack
        .sublist(0, original.historyStack.length - 1);
    final updated = original.copyWith(
        history: prevHistory, historyStack: newStack);
    final newList = [...state.employees];
    newList[index] = updated;

    final result = await optimisticUpdate(
      tag:        _tagUndoSalary,
      guarded:    false,
      optimistic: () => state = state.copyWith(employees: newList),
      persist:    () => ref.read(undoSalaryUseCaseProvider).call(index),
      rollback:   (prev) => state = prev,
    );
    if (result is OptimisticSuccess) {
      ref.invalidate(financeNotifierProvider);
    }
  }

  // ── RESET SALARY ─────────────────────────────────────────────
  Future<void> resetSalary(int index) async {
    if (index < 0 || index >= state.employees.length) return;
    final newList = [...state.employees];
    newList[index] = state.employees[index]
        .copyWith(history: [], historyStack: []);

    final result = await optimisticUpdate(
      tag:        _tagResetSalary,
      guarded:    false,
      optimistic: () => state = state.copyWith(employees: newList),
      persist:    () => ref.read(resetSalaryUseCaseProvider).call(index),
      rollback:   (prev) => state = prev,
    );
    if (result is OptimisticSuccess) {
      ref.invalidate(financeNotifierProvider);
    }
  }

  // ── RESET ─────────────────────────────────────────────────────
  Future<void> resetForNewUser() async {
    clearActiveOperations();
    await ref.read(resetEmployeesUseCaseProvider).call();
    state = const EmployeesState();
  }

  // ✅ Typed access
  List<EmployeeEntity> get employees => state.employees;
}
