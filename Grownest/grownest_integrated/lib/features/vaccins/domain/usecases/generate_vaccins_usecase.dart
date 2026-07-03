import '../entities/vaccin_entity.dart';

// ============================================================
// GENERATE VACCINS USE CASE
// ✅ programme défini ICI et UNIQUEMENT ICI.
// Pure function — no storage, no Flutter, no mutation.
// ============================================================

class GenerateVaccinsUseCase {
  const GenerateVaccinsUseCase();

  // ── Single source of truth for vaccination schedule ───────
  static const Map<int, String> programme = {
    7:  'Newcastle',
    10: 'Gumboro',
    18: 'Gumboro 2',
    21: 'Newcastle 2',
  };

  // ── Main call ─────────────────────────────────────────────
  /// Generates visible VaccinEntity list sorted by scheduledDay.
  /// [lots]           — raw lot maps from PouletNotifier.state
  /// [existingVaccins]— persisted vaccins (to preserve status)
  List<VaccinEntity> call({
    required List<Map<String, dynamic>> lots,
    required List<VaccinEntity>         existingVaccins,
  }) {
    final result = <VaccinEntity>[];
    final byId   = {for (final v in existingVaccins) v.id: v};

    for (final lot in lots) {
      final dateStr = lot['date']?.toString();
      if (dateStr == null) continue;
      final start = DateTime.tryParse(dateStr);
      if (start == null) continue;

      final lotId = lot['nom']?.toString() ?? '';
      final age   = DateTime.now().difference(start).inDays;

      for (final entry in programme.entries) {
        if (age < entry.key) continue;
        final id       = '${lotId}_${entry.key}';
        final existing = byId[id];

        if (existing != null) {
          if (!existing.isDeleted) result.add(existing);
        } else {
          result.add(VaccinEntity(
            id:           id,
            lotId:        lotId,
            name:         entry.value,
            scheduledDay: entry.key,
          ));
        }
      }
    }

    result.sort((a, b) => a.scheduledDay.compareTo(b.scheduledDay));
    return result;
  }

  /// Returns only newly generated vaccins not in existing list.
  List<VaccinEntity> newVaccinsOnly({
    required List<Map<String, dynamic>> lots,
    required List<VaccinEntity>         existingVaccins,
  }) {
    final existingIds = existingVaccins.map((v) => v.id).toSet();
    return call(lots: lots, existingVaccins: existingVaccins)
        .where((v) => !existingIds.contains(v.id))
        .toList();
  }
}
