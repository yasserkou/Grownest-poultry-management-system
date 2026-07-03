import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/poulet_notifier.dart';
import '../../domain/entities/poulet.dart';
import '../../../transactions/presentation/state/ventes_notifier.dart';

class CycleScreen extends ConsumerStatefulWidget {
  const CycleScreen({super.key});

  @override
  ConsumerState<CycleScreen> createState() => _CycleScreenState();
}

class _CycleScreenState extends ConsumerState<CycleScreen> {
  final Set<String> _processedLots = {};

  @override
  void initState() {
    super.initState();
    // ✅ FIXED: single addPostFrameCallback in initState — not in itemBuilder
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkAllLots());
  }

  bool _isChecking = false;

  Future<void> _checkAllLots() async {
    if (_isChecking) return;
    _isChecking = true;
    try {
      // ✅ reads typed entities — no Map
      final entities = ref.read(pouletNotifierProvider).entities;
      for (final lot in entities) {
        final dateEntree = DateTime.tryParse(lot.date);
        if (dateEntree == null) continue;
        final day = DateTime.now().difference(dateEntree).inDays;
        _checkAndAddLot(lot, day.clamp(0, 45), 45);
      }
    } finally {
      _isChecking = false;
    }
  }

  Future<void> _checkAndAddLot(
      PouletEntity lot, int displayedDay, int totalDays) async {
    if (displayedDay < totalDays) return;
    if (lot.addedToVentes) return;
    if (_processedLots.contains(lot.nom)) return;

    _processedLots.add(lot.nom);
    await ref.read(ventesNotifierProvider.notifier).addVente({
      'nom':    lot.nom,
      'nombre': lot.nombre,
      'prix':   lot.prix,
      'date':   lot.date,
    });
    if (!mounted) return;
    // ✅ updateLotByNom via typed entity.toMap()
    final updatedMap = lot.copyWith(addedToVentes: true).toMap();
    await ref.read(pouletNotifierProvider.notifier).updateLotByNom(updatedMap);
  }

  @override
  Widget build(BuildContext context) {
    // ✅ typed entities — no .lots Map getter
    final currentEntities = ref.watch(pouletNotifierProvider).entities;
    // initState handles lot cycle check — no callbacks in build()

    return Scaffold(
      appBar: AppBar(
        title: const Text("Cycle d'élevage"),
        backgroundColor: Colors.green[700],
        elevation: 2,
      ),
      body: ListView.builder(
        itemCount: currentEntities.length,
        itemBuilder: (context, index) {
          final lot = currentEntities[index];

          final dateEntree = DateTime.tryParse(lot.date);
          int day = 0;
          if (dateEntree != null) {
            day = DateTime.now().difference(dateEntree).inDays;
          }
          const int totalDays   = 45;
          final int displayedDay = day.clamp(0, totalDays);
          final double progress  = (displayedDay / totalDays).clamp(0.0, 1.0);

          String stage;
          Color  stageColor;
          if (displayedDay <= 14) {
            stage = 'Démarrage'; stageColor = Colors.orange;
          } else if (displayedDay <= 30) {
            stage = 'Croissance'; stageColor = Colors.blue;
          } else {
            stage = 'Finition'; stageColor = Colors.green;
          }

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
              Text(lot.nom,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text("Date entrée : ${lot.date}"),
              Text("Poulets vivants : ${lot.vivants}",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.blue)),
              const SizedBox(height: 10),
              Row(children: [
                Text('Phase : $stage',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: stageColor)),
              ]),
              const SizedBox(height: 10),
              Stack(clipBehavior: Clip.none, children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: LinearProgressIndicator(
                    value: progress, minHeight: 14,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: AlwaysStoppedAnimation(stageColor),
                  ),
                ),
                if (displayedDay >= totalDays)
                  Positioned(
                    top: -25, right: 0,
                    child: Icon(Icons.store_rounded,
                        color: Colors.green.shade700, size: 22),
                  ),
              ]),
              const SizedBox(height: 6),
              Text('Jour $displayedDay / $totalDays'),
            ]),
          );
        },
      ),
    );

  }
}
