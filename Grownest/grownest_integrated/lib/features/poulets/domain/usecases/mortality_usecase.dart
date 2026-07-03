import '../repositories/poulet_repository.dart';

/// MortalityUseCase — pure function, does NOT mutate the input parameter.
/// Returns the updated lot map so the caller (notifier) can use it.
class MortalityUseCase {
  final PouletRepository _repository;
  const MortalityUseCase(this._repository);

  Future<Map<String, dynamic>> call({
    required Map<String, dynamic> lot,
    required int mortsToday,
  }) async {
    final nombreTotal  = (lot['nombre'] as num?)?.toInt() ?? 0;
    final mortsActuels = (lot['morts']   as num?)?.toInt() ?? 0;

    final newMorts = (mortsActuels + mortsToday).clamp(0, nombreTotal);
    final newPercentage = nombreTotal > 0
        ? ((newMorts / nombreTotal) * 100).clamp(0.0, 100.0)
        : 0.0;

    int jour = 0;
    try {
      final start = DateTime.tryParse(lot['date'] ?? '') ?? DateTime.now();
      jour = DateTime.now().difference(start).inDays;
    } catch (_) {}

    // ✅ Pure function — create a NEW map, never mutate the input
    final updated = Map<String, dynamic>.from(lot)
      ..['morts']          = newMorts
      ..['mortPercentage'] = newPercentage
      ..['jour']           = jour;

    await _repository.updateLotByNom(updated);
    return updated;
  }
}
