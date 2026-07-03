import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../poulets/presentation/state/poulet_notifier.dart';
import '../../../poulets/domain/entities/poulet.dart';
import '../../../poulets/presentation/state/hangar_notifier.dart';
import '../state/ventes_notifier.dart';
import 'vente_detail_screen.dart';

// ============================================================
// VENTES SCREEN — Pure UI, zero business logic
// All sale logic delegated to VentesNotifier.sellLot()
// VentesSoldLocalDataSource accessed only through VentesNotifier
// ============================================================

class VentesScreen extends ConsumerStatefulWidget {
  final PouletEntity? lot;

  const VentesScreen({super.key, this.lot});

  @override
  ConsumerState<VentesScreen> createState() => _VentesScreenState();
}

class _VentesScreenState extends ConsumerState<VentesScreen> {
  // ── Local UI state only: quantities and amounts for display ─
  final Map<String, int>    _soldQ  = {};
  final Map<String, int>    _bonusQ = {};
  final Map<String, double> _soldA  = {};
  final Map<String, double> _bonusA = {};

  List<PouletEntity> _soldLots = [];
  final List<String>         _selectedSoldNoms = [];
  bool _progressLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      ref.read(hangarNotifierProvider.notifier).loadHangars();
      final sold = await ref
          .read(ventesNotifierProvider.notifier)
          .getSoldLots();
      if (!mounted) return;
      setState(() => _soldLots = sold.map(PouletEntity.fromMap).toList());
      // ✅ Load all lot progress in initState — no async in build/builder
      await _loadAllProgress(
          ref.read(pouletNotifierProvider).entities);
    });
  }

  // ✅ Single batch load — no Future.microtask in build()
  Future<void> _loadAllProgress(List<PouletEntity> lots) async {
    if (_progressLoaded) return;
    _progressLoaded = true;
    for (final lot in lots) {
      final nom = lot.nom;
      if (nom.isEmpty || _soldQ.containsKey(nom)) continue;
      final progress = await ref
          .read(ventesNotifierProvider.notifier)
          .getLotProgress(nom);
      if (progress != null && mounted) {
        setState(() {
          _soldQ[nom]  = progress['sold']   ?? 0;
          _bonusQ[nom] = progress['bonus']  ?? 0;
          _soldA[nom]  = _toDouble(progress['soldAmount']);
          _bonusA[nom] = _toDouble(progress['bonusAmount']);
        });
      }
    }
  }

  double _toDouble(dynamic v) {
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  Future<void> _deleteSelectedSold() async {
    for (final nom in List.from(_selectedSoldNoms)) {
      // ✅ via Notifier
      await ref.read(ventesNotifierProvider.notifier).removeSoldLot(nom);
    }
    if (!mounted) return;
    setState(() {
      _soldLots.removeWhere((l) => _selectedSoldNoms.contains(l.nom));
      _selectedSoldNoms.clear();
    });
  }

  Widget _lotCard(PouletEntity lot) {
    final String nom          = lot.nom;
    final int    totalQ       = lot.restants;
    final int    sold         = _soldQ[nom]  ?? _toDouble(lot.sold).toInt();
    final int    bonus        = _bonusQ[nom] ?? _toDouble(lot.bonus).toInt();
    final double soldAmt      = _soldA[nom]  ?? _toDouble(lot.soldAmount);
    final double bonusAmt     = _bonusA[nom] ?? _toDouble(lot.bonusAmount);
    final bool   fullySold    = sold >= totalQ;

    // ✅ Progress loaded in initState — no async here

    final _parsedDate  = DateTime.tryParse(lot.date) ?? DateTime.now();
    final dateMaturite = _parsedDate.add(const Duration(days: 45));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 12, offset: const Offset(0, 5))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(nom, style: const TextStyle(
            fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 5),
        Text('Quantité nette : $totalQ'),
        Text('Date 45 jours : '
            '${dateMaturite.day}/${dateMaturite.month}/${dateMaturite.year}'),
        const SizedBox(height: 5),
        Text('Quantité vendue : $sold / $totalQ',
            style: TextStyle(
                fontWeight: FontWeight.bold,
                color: sold > 0 ? Colors.blue : Colors.grey)),
        if (sold > 0 || bonus > 0)
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Prix vendu : ${soldAmt.toStringAsFixed(2)} DA',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.green)),
            if (bonus > 0)
              Text('Bonus : $bonus → ${bonusAmt.toStringAsFixed(2)} DA',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.red)),
          ]),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.bottomRight,
          child: GestureDetector(
            onTap: fullySold ? null : () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => VenteDetailScreen(
                      lot: lot, remainingQuantity: totalQ - sold),
                ),
              );
              if (!mounted || result == null || result is! Map) return;

              final int    qSold   = result['quantity'] ?? 0;
              final int    bSold   = result['bonus']    ?? 0;
              final double price   = _toDouble(result['price']);

              // ✅ ALL business logic in Notifier — UI just receives result
              final outcome = await ref
                  .read(ventesNotifierProvider.notifier)
                  .sellLot(
                    lot:                lot.toMap(),
                    quantitySold:       qSold,
                    bonusSold:          bSold,
                    amount:             price,
                    currentSold:        sold,
                    currentBonus:       bonus,
                    currentSoldAmount:  soldAmt,
                    currentBonusAmount: bonusAmt,
                    totalQuantity:      totalQ,
                  );

              if (!mounted) return;

              // Update display state with returned values
              final newSold  = sold  + qSold;
              final newBonus = bonus + bSold;
              final prixB = (bSold > 0 && qSold > 0)
                  ? (price / qSold) * bSold : 0.0;

              setState(() {
                _soldQ[nom]  = newSold;
                _bonusQ[nom] = newBonus;
                _soldA[nom]  = soldAmt  + price;
                _bonusA[nom] = bonusAmt + prixB;
                if (outcome.fullySold && outcome.snapshot != null &&
                    !_soldLots.any((l) => l.nom == nom)) {
                  _soldLots.add(PouletEntity.fromMap(outcome.snapshot!));
                }
              });
            },
            child: Container(
              decoration: BoxDecoration(
                color: fullySold ? Colors.grey.shade400 : Colors.green,
                borderRadius: BorderRadius.circular(10),
              ),
              padding: const EdgeInsets.all(10),
              child: const Icon(Icons.store, color: Colors.white, size: 28),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _soldLotCard(PouletEntity lot) {
    final String nom        = lot.nom;
    final bool   isSelected = _selectedSoldNoms.contains(nom);
    final bool   selMode    = _selectedSoldNoms.isNotEmpty;
    final int    totalQ     = _toDouble(lot.nombre).toInt() -
                              _toDouble(lot.morts).toInt();
    final int    sold       = _toDouble(lot.sold).toInt();
    final int    bonus      = _toDouble(lot.bonus).toInt();
    final double totalPrice = _toDouble(lot.soldAmount);
    final double totalBonus = _toDouble(lot.bonusAmount);
    final _parsedDate  = DateTime.tryParse(lot.date) ?? DateTime.now();
    final dateMaturite = _parsedDate.add(const Duration(days: 45));

    return GestureDetector(
      onLongPress: () {
        if (!_selectedSoldNoms.contains(nom)) {
          setState(() => _selectedSoldNoms.add(nom));
        }
      },
      onTap: selMode
          ? () => setState(() {
                if (isSelected) _selectedSoldNoms.remove(nom);
                else            _selectedSoldNoms.add(nom);
              })
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green[50] : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isSelected
              ? Border.all(color: Colors.green, width: 2) : null,
          boxShadow: [BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12, offset: const Offset(0, 5))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(nom, style: const TextStyle(
              fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text('Quantité nette : $totalQ'),
          Text('Date 45 jours : '
              '${dateMaturite.day}/${dateMaturite.month}/${dateMaturite.year}'),
          const SizedBox(height: 5),
          Text('Quantité vendue : $sold / $totalQ',
              style: const TextStyle(
                  fontWeight: FontWeight.bold, color: Colors.blue)),
          if (sold > 0 || bonus > 0)
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Prix vendu : ${totalPrice.toStringAsFixed(2)} DA',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.green)),
              if (bonus > 0)
                Text('Bonus : $bonus → ${totalBonus.toStringAsFixed(2)} DA',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.red)),
            ]),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.bottomRight,
            child: Container(
              decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(10)),
              padding: const EdgeInsets.all(10),
              child: const Icon(Icons.store, color: Colors.white, size: 28),
            ),
          ),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lots      = ref.watch(pouletNotifierProvider).entities;
    final hangars   = ref.watch(hangarNotifierProvider).hangars;
    final selMode   = _selectedSoldNoms.isNotEmpty;

    if (widget.lot != null) {
      return Scaffold(
        appBar: AppBar(
            title: const Text('Vente du lot'),
            backgroundColor: Colors.green),
        body: ListView(children: [_lotCard(widget.lot!)]),
      );
    }

    final maturedLots = lots.where((l) {
      final d = DateTime.tryParse(l.date);
      if (d == null) return false;
      return DateTime.now().difference(d).inDays >= 45;
    }).toList();

    final List<Widget> sections = [];
    for (final h in hangars) {
      final hlList = maturedLots.where((l) => l.hangarId == h.id).toList();
      if (hlList.isNotEmpty) sections.add(_lotCard(hlList.first));
    }
    for (final l in maturedLots.where((l) => (l.hangarId ?? '').isEmpty)) {
      sections.add(_lotCard(l));
    }
    for (final l in _soldLots) {
      sections.add(_soldLotCard(l));
    }

    return Scaffold(
      appBar: AppBar(
        title: selMode
            ? Row(children: [
                const Icon(Icons.check_circle),
                const SizedBox(width: 8),
                Text('${_selectedSoldNoms.length} sélectionné'),
              ])
            : const Text('Ventes'),
        backgroundColor: Colors.green,
        actions: [
          if (selMode)
            IconButton(
                icon: const Icon(Icons.delete),
                onPressed: _deleteSelectedSold),
        ],
      ),
      body: sections.isEmpty
          ? const Center(child: Text('Aucun lot prêt à la vente'))
          : ListView(children: sections),
    );
  }
}
