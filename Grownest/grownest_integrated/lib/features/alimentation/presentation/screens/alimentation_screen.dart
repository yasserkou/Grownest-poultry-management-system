import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/alimentation_notifier.dart';
import '../../../../app/dependency_injection.dart';
import '../../../poulets/presentation/state/poulet_notifier.dart';
import '../../../poulets/presentation/state/hangar_notifier.dart';
import '../../../poulets/domain/entities/poulet.dart';
import '../../../poulets/domain/entities/hangar_entity.dart';
import '../../../poulets/domain/entities/food_entity.dart';
import '../../../alerts/presentation/state/alerts_notifier.dart';

// ============================================================
// ALIMENTATION SCREEN — typed entities, zero Maps in UI
// ============================================================

class AlimentationScreen extends ConsumerStatefulWidget {
  final VoidCallback? onUpdate;
  const AlimentationScreen({super.key, this.onUpdate});

  @override
  ConsumerState<AlimentationScreen> createState() =>
      _AlimentationScreenState();
}

class _AlimentationScreenState extends ConsumerState<AlimentationScreen> {
  // ── Cached computations ───────────────────────────────────
  Map<String, ({HangarEntity hangar, List<PouletEntity> lots})> _groupedCache = {};
  Map<String, double> _summaryCache  = {};
  double              _totalAllFoods = 0.0;
  String _lastLotsKey    = '';
  String _lastHangarsKey = '';

  void _recompute(
      List<PouletEntity> lots, List<HangarEntity> hangars) {
    final lk = lots.map((l) => '${l.nom}_${l.foods.map((f) => f.type + f.quantity.toString()).join(",")}').join('|');
    final hk = hangars.map((h) => h.id).join('|');
    if (lk == _lastLotsKey && hk == _lastHangarsKey) return;
    _lastLotsKey    = lk;
    _lastHangarsKey = hk;

    _groupedCache = {};
    for (final h in hangars) {
      if (h.id.isEmpty) continue;
      _groupedCache[h.id] = (hangar: h, lots: []);
    }
    for (final lot in lots) {
      final hId = lot.hangarId ?? '';
      if (hId.isNotEmpty && _groupedCache.containsKey(hId)) {
        _groupedCache[hId] = (
          hangar: _groupedCache[hId]!.hangar,
          lots: [..._groupedCache[hId]!.lots, lot],
        );
      }
    }
    _groupedCache.removeWhere((_, v) => v.lots.isEmpty);

    _summaryCache = {};
    for (final lot in lots) {
      for (final food in lot.foods) {
        if (food.type.isEmpty) continue;
        _summaryCache[food.type] =
            (_summaryCache[food.type] ?? 0) + food.quantity;
      }
    }
    _totalAllFoods = _summaryCache.values.fold(0.0, (a, b) => a + b);
  }

  String _fmt(double v) =>
      v % 1 == 0 ? v.toInt().toString() : v.toStringAsFixed(2);

  // ── ADD FOOD ─────────────────────────────────────────────
  Future<void> _addFood(PouletEntity lot) async {
    final typeCtrl  = TextEditingController();
    final qtyCtrl   = TextEditingController();
    final priceCtrl = TextEditingController();

    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text("Ajouter nourriture pour ${lot.nom}"),
        content: SingleChildScrollView(
          child: Column(children: [
            TextField(controller: typeCtrl,
                decoration: const InputDecoration(labelText: 'Nom de la nourriture')),
            TextField(controller: qtyCtrl, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Quantité initiale (kg)')),
            TextField(controller: priceCtrl, keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Prix (DZD)')),
          ]),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx, false), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              if (typeCtrl.text.isEmpty || (double.tryParse(qtyCtrl.text) ?? 0) <= 0) return;
              Navigator.pop(dCtx, true);
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    final typeName = typeCtrl.text.trim();
    final qty      = double.tryParse(qtyCtrl.text) ?? 0;
    final price    = double.tryParse(priceCtrl.text) ?? 0;
    typeCtrl.dispose(); qtyCtrl.dispose(); priceCtrl.dispose();

    if (!mounted || ok != true || typeName.isEmpty || qty <= 0) return;

    // ← يستدعي AlimentationNotifier الذي يرسل POST /api/tracking/feed/
    final updatedMap = await ref.read(alimentationNotifierProvider.notifier)
        .addFoodToLot(
          lot:      lot.toMap(),
          foodType: typeName,
          quantity: qty,
          price:    price,
        );

    if (!mounted) return;
    if (updatedMap != null) {
      await ref.read(pouletNotifierProvider.notifier).updateLotByNom(updatedMap);
    }
    widget.onUpdate?.call();
  }

  // ── RECORD CONSUMPTION ───────────────────────────────────
  Future<void> _recordConsumption(PouletEntity lot, FoodEntity food) async {
    final ctrl = TextEditingController();
    final double? consumed = await showDialog<double>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text("Consommation pour ${food.type}"),
        content: TextField(controller: ctrl, keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Quantité consommée (kg)')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              double v = double.tryParse(ctrl.text) ?? 0;
              if (v <= 0) return;
              if (v > food.quantity) v = food.quantity;
              Navigator.pop(dCtx, v);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    if (!mounted || consumed == null) return;

    // ← يستدعي AlimentationNotifier الذي يرسل POST /api/tracking/feed/{id}/consume/
    final updatedMap = await ref.read(alimentationNotifierProvider.notifier)
        .recordConsumption(
          lot:      lot.toMap(),
          foodType: food.type,
          consumed: consumed,
        );

    if (!mounted) return;
    if (updatedMap != null) {
      await ref.read(pouletNotifierProvider.notifier).updateLotByNom(updatedMap);
    }
    widget.onUpdate?.call();
    setState(() {});
  }

  // ── ADD MORE FOOD ────────────────────────────────────────
  Future<void> _addMoreFood(PouletEntity lot, FoodEntity food) async {
    final qCtrl = TextEditingController();
    final pCtrl = TextEditingController();
    final Map<String, double>? result = await showDialog<Map<String, double>>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text("Ajouter quantité pour ${food.type}"),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: qCtrl, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Quantité ajoutée (kg)')),
          TextField(controller: pCtrl, keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Prix ajouté (DZD)')),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dCtx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              final a = double.tryParse(qCtrl.text) ?? 0;
              final p = double.tryParse(pCtrl.text) ?? 0;
              if (a <= 0) return;
              Navigator.pop(dCtx, {'added': a, 'price': p});
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
    qCtrl.dispose(); pCtrl.dispose();
    if (!mounted || result == null) return;

    final added = result['added']!;
    final price = result['price']!;

    // ← يستدعي AlimentationNotifier الذي يرسل POST /api/tracking/feed/
    final updatedMap = await ref.read(alimentationNotifierProvider.notifier)
        .addMoreFood(
          lot:      lot.toMap(),
          foodType: food.type,
          added:    added,
          price:    price,
        );

    if (!mounted) return;
    if (updatedMap != null) {
      await ref.read(pouletNotifierProvider.notifier).updateLotByNom(updatedMap);
    }
    widget.onUpdate?.call();
  }

  @override
  Widget build(BuildContext context) {
    final entities = ref.watch(pouletNotifierProvider).entities;
    final hangars  = ref.watch(hangarNotifierProvider).hangars;

    _recompute(entities, hangars);
    final grouped       = _groupedCache;
    final globalSummary = _summaryCache;

    return Scaffold(
      appBar: AppBar(
          title: const Text('Alimentation'),
          backgroundColor: Colors.orange,
          elevation: 4),
      body: SafeArea(
        child: grouped.isEmpty
            ? const Center(child: Text('Aucun hangar avec lot disponible',
                style: TextStyle(fontSize: 16, color: Colors.grey)))
            : ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  // ── Global summary ─────────────────────
                  if (globalSummary.isNotEmpty) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.orange.shade700, Colors.orange.shade400],
                          begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [BoxShadow(
                            color: Colors.orange.withValues(alpha: 0.35),
                            blurRadius: 14, offset: const Offset(0, 6))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(children: [
                            Icon(Icons.inventory_2_outlined, color: Colors.white, size: 22),
                            SizedBox(width: 8),
                            Text('Stock total — tous les hangars',
                                style: TextStyle(color: Colors.white,
                                    fontWeight: FontWeight.bold, fontSize: 15)),
                          ]),
                          const SizedBox(height: 12),
                          ...globalSummary.entries.map((e) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(children: [
                                  const Icon(Icons.grain, color: Colors.white70, size: 16),
                                  const SizedBox(width: 6),
                                  Text(e.key, style: const TextStyle(
                                      color: Colors.white, fontSize: 14)),
                                ]),
                                Text('${_fmt(e.value)} kg',
                                    style: const TextStyle(color: Colors.white,
                                        fontWeight: FontWeight.bold, fontSize: 14)),
                              ],
                            ),
                          )),
                          if (globalSummary.length > 1) ...[
                            const Divider(color: Colors.white38, height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Total général', style: TextStyle(
                                    color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                                Text('${_fmt(_totalAllFoods)} kg',
                                    style: const TextStyle(color: Colors.white,
                                        fontWeight: FontWeight.bold, fontSize: 16)),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  // ── Cards per hangar ───────────────────
                  ...grouped.entries.map((entry) {
                    final hangar = entry.value.hangar;
                    final lots   = entry.value.lots;

                    return Card(
                      elevation: 6,
                      shadowColor: Colors.orange.withValues(alpha: 0.3),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              const Icon(Icons.warehouse_outlined,
                                  color: Colors.orange),
                              const SizedBox(width: 8),
                              Text('Hangar: ${hangar.nom}',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16)),
                            ]),
                            const SizedBox(height: 10),
                            // ✅ typed PouletEntity
                            ...lots.map((lot) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 4, top: 6, bottom: 4),
                                  child: Text('Lot: ${lot.nom}',
                                      style: TextStyle(
                                          color: Colors.orange.shade700,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 13)),
                                ),
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.orange,
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12))),
                                  onPressed: () => _addFood(lot),
                                  icon: const Icon(Icons.add),
                                  label: const Text('Ajouter type de nourriture'),
                                ),
                                ...lot.foods.map((food) => Card(
                                  elevation: 3,
                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12)),
                                  child: ListTile(
                                    leading: const Icon(Icons.grain,
                                        color: Colors.orange),
                                    title: Text(food.type,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold)),
                                    subtitle: Text(
                                        "Quantité: ${_fmt(food.quantity)} kg"),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.add_circle,
                                              color: Colors.green),
                                          onPressed: () =>
                                              _addMoreFood(lot, food),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.edit,
                                              color: Colors.blue),
                                          onPressed: () =>
                                              _recordConsumption(lot, food),
                                        ),
                                      ],
                                    ),
                                  ),
                                )),
                              ],
                            )),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
      ),
    );
  }
}
