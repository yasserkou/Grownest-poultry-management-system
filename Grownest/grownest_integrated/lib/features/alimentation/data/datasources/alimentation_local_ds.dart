/// Alimentation operations are stored inside the lot's 'foods' list,
/// which is managed by PouletLocalDataSource.
/// This datasource is a thin wrapper that reads/writes food data
/// through the poulet storage layer.
///
/// Note: actual persistence is via PouletRepository.updateLotByNom().
/// This class provides helper methods for food manipulation logic.
class AlimentationLocalDataSource {
  AlimentationLocalDataSource();

  // ── Parse foods from a lot map ────────────────────────────
  List<Map<String, dynamic>> getFoodsFromLot(Map<String, dynamic> lot) {
    final raw = lot['foods'] as List? ?? [];
    return raw.map((f) => Map<String, dynamic>.from(f as Map)).toList();
  }

  // ── Add food to a lot copy (pure, no mutation) ────────────
  Map<String, dynamic> addFood(
    Map<String, dynamic> lot,
    Map<String, dynamic> food,
  ) {
    final foods = getFoodsFromLot(lot);
    foods.add({
      'type':     food['type'],
      'quantity': food['quantity'],
      'consumed': 0.0,
      'price':    food['price'] ?? 0.0,
    });
    return {...lot, 'foods': foods};
  }

  // ── Record consumption (pure) ────────────────────────────
  /// Returns updated lot. If newQty <= 0, removes the food entry.
  Map<String, dynamic> recordConsumption(
    Map<String, dynamic> lot,
    String foodType,
    double consumed,
  ) {
    final foods = getFoodsFromLot(lot);
    final idx   = foods.indexWhere((f) => f['type'] == foodType);
    if (idx < 0) return lot;

    final current = (foods[idx]['quantity'] as num?)?.toDouble() ?? 0;
    final newQty  = (current - consumed).clamp(0.0, double.infinity);

    if (newQty <= 0) {
      foods.removeAt(idx);
    } else {
      foods[idx] = {
        ...foods[idx],
        'consumed': ((foods[idx]['consumed'] as num?)?.toDouble() ?? 0) + consumed,
        'quantity': newQty,
      };
    }
    return {...lot, 'foods': foods};
  }

  // ── Add more quantity to existing food (pure) ─────────────
  Map<String, dynamic> addMoreFood(
    Map<String, dynamic> lot,
    String foodType,
    double added,
    double addedPrice,
  ) {
    final foods = getFoodsFromLot(lot);
    final idx   = foods.indexWhere((f) => f['type'] == foodType);
    if (idx < 0) return lot;

    foods[idx] = {
      ...foods[idx],
      'quantity': ((foods[idx]['quantity'] as num?)?.toDouble() ?? 0) + added,
      'price':    ((foods[idx]['price']    as num?)?.toDouble() ?? 0) + addedPrice,
    };
    return {...lot, 'foods': foods};
  }
}
