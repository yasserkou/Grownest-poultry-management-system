import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/poulet_notifier.dart';
import '../../domain/entities/poulet.dart';
import '../../../alerts/presentation/state/alerts_notifier.dart';

class PouletMortalityScreen extends ConsumerStatefulWidget {
  final VoidCallback? onUpdate;
  const PouletMortalityScreen({super.key, this.onUpdate});

  @override
  ConsumerState<PouletMortalityScreen> createState() =>
      _PouletMortalityScreenState();
}

class _PouletMortalityScreenState
    extends ConsumerState<PouletMortalityScreen> {

  Future<void> _addMortality(PouletEntity lot) async {
    final scaffold = ScaffoldMessenger.of(context);
    final restant  = lot.restants;

    if (restant <= 0) {
      scaffold.showSnackBar(const SnackBar(
        content: Text('❌ Limite atteinte'),
        backgroundColor: Colors.red,
        duration: Duration(seconds: 1),
      ));
      return;
    }

    final ctrl = TextEditingController();
    final int? mortsToday = await showDialog<int>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text("Ajouter mortalité pour ${lot.nom}"),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
              labelText: "Nombre de poulets morts (max $restant)"),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dCtx),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              final v = int.tryParse(ctrl.text.trim()) ?? 0;
              if (v <= 0) return;
              if (v > restant) { Navigator.pop(dCtx, -1); return; }
              Navigator.pop(dCtx, v);
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
    ctrl.dispose();

    if (!mounted || mortsToday == null) return;

    if (mortsToday == -1) {
      scaffold.showSnackBar(SnackBar(
        content: Text('❌ Maximum autorisé: $restant'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 1),
      ));
      return;
    }

    // ✅ passes typed PouletEntity — no Map
    await ref.read(pouletNotifierProvider.notifier)
        .addMortality(lot: lot, mortsToday: mortsToday);

    if (!mounted) return;
    widget.onUpdate?.call();

    final updated = ref.read(pouletNotifierProvider).entities
        .firstWhere((e) => e.nom == lot.nom, orElse: () => lot);

    if (updated.mortPercentage >= 20) {
      if (!mounted) return;
      await ref.read(alertsNotifierProvider.notifier).addMortalityAlert(
            lot:    updated.nom,
            reason: 'Mortalité élevée',
            number: updated.morts,
            date:   DateTime.now().toString().split(' ')[0],
          );
      scaffold.showSnackBar(SnackBar(
        content: Text(
            '⚠️ Le lot ${updated.nom} a dépassé 20% de mortalité !'),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ reads List<PouletEntity> directly — no .lots Map getter
    final entities = ref.watch(pouletNotifierProvider).entities;

    return Scaffold(
      appBar: AppBar(
          title: const Text('Mortalité des Poulets'),
          backgroundColor: Colors.green),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: entities.isEmpty
            ? Center(
                child: Text('Aucun lot disponible',
                    style: TextStyle(
                        fontSize: 18, color: Colors.grey.shade600)))
            : ListView.builder(
                itemCount: entities.length,
                itemBuilder: (context, index) {
                  final lot  = entities[index];
                  final _lotDateParsed = DateTime.tryParse(lot.date);
                  final jour = _lotDateParsed != null ? DateTime.now().difference(_lotDateParsed!).inDays : 0;

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(lot.nom,
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold)),
                        const SizedBox(height: 5),
                        Text("Nombre total: ${lot.nombre}"),
                        Text("Morts: ${lot.morts}"),
                        Text(
                            "Mortalité: ${lot.mortPercentage.toStringAsFixed(1)}%"),
                        Text("Jour: $jour"),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton.icon(
                            onPressed: () => _addMortality(lot),
                            icon: const Icon(Icons.add),
                            label: const Text('Ajouter mortalité'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red[400],
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
