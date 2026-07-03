import '../repositories/employees_repository.dart';

class RemoveEmployeesUseCase {
  final EmployeesRepository _repo;
  const RemoveEmployeesUseCase(this._repo);

  Future<void> call(List<int> indexes) {
    final sorted = [...indexes]..sort((b, a) => a.compareTo(b));
    return _repo.removeAtIndexes(sorted);
  }
}
