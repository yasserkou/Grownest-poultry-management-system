import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/vaccins_notifier.dart';
import '../../../alerts/presentation/state/alerts_notifier.dart';

class VaccinsScreen extends ConsumerWidget {
  final Function(int)? onUpdate;
  const VaccinsScreen({super.key, this.onUpdate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s       = ref.watch(vaccinsNotifierProvider);
    final selMode = s.selectionMode;

    ref.listen<VaccinsState>(vaccinsNotifierProvider, (_, next) {
      onUpdate?.call(next.pendingCount);
    });

    return Scaffold(
      appBar: AppBar(
        title: selMode
            ? Text('${s.selectedIds.length} sélectionné(s)')
            : const Text('Vaccins'),
        backgroundColor: selMode ? Colors.red[700] : Colors.green,
        actions: [
          if (selMode)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () =>
                  ref.read(vaccinsNotifierProvider.notifier).deleteSelected(),
            ),
        ],
      ),
      body: s.isLoading
          ? const Center(child: CircularProgressIndicator())
          : s.vaccins.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.vaccines,
                          size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      const Text(
                        'Aucun vaccin programmé',
                        style:
                            TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Les vaccins apparaissent selon l\'âge des lots',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey[400]),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: s.vaccins.length,
                  itemBuilder: (context, index) {
                    final vaccin     = s.vaccins[index];
                    final isSelected =
                        s.selectedIds.contains(vaccin.id);
                    final color =
                        vaccin.isPending ? Colors.orange : Colors.green;

                    return GestureDetector(
                      onLongPress: () => ref
                          .read(vaccinsNotifierProvider.notifier)
                          .startSelection(vaccin.id),
                      onTap: () {
                        if (selMode) {
                          ref
                              .read(vaccinsNotifierProvider.notifier)
                              .toggleSelection(vaccin.id);
                        }
                      },
                      child: Container(
                        margin:
                            const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? Colors.green.withValues(alpha: 0.25)
                              : Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.grey.withValues(alpha: 0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Row(children: [
                          // ── Status circle ──────────────
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle),
                            child: const Icon(Icons.vaccines,
                                color: Colors.white),
                          ),
                          const SizedBox(width: 15),
                          // ── Name + info ────────────────
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${vaccin.name} — ${vaccin.lotId}',
                                  style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Jour ${vaccin.scheduledDay}',
                                  style: const TextStyle(
                                      color: Colors.black54,
                                      fontSize: 13),
                                ),
                                if (vaccin.isDone &&
                                    vaccin.dateDone != null)
                                  Text(
                                    'Fait le: ${vaccin.dateDone!.substring(0, 10)}',
                                    style: TextStyle(
                                        color: Colors.green[600],
                                        fontSize: 12),
                                  ),
                              ],
                            ),
                          ),
                          // ── Bouton Fait / badge ────────
                          GestureDetector(
                            onTap: vaccin.isDone
                                ? null
                                : () async {
                                    // 1) Marquer fait dans vaccins
                                    await ref
                                        .read(vaccinsNotifierProvider
                                            .notifier)
                                        .markDone(vaccin.id);

                                    // 2) Créer alerte vaccin ───
                                    final today = DateTime.now()
                                        .toString()
                                        .substring(0, 10);
                                    await ref
                                        .read(alertsNotifierProvider
                                            .notifier)
                                        .addVaccinAlert(
                                          lot:          vaccin.lotId,
                                          vaccinName:   vaccin.name,
                                          scheduledDay: vaccin.scheduledDay,
                                          date:         today,
                                        );
                                  },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: color.withValues(alpha: 0.15),
                                borderRadius:
                                    BorderRadius.circular(20),
                              ),
                              child: Text(
                                vaccin.statusLabel,
                                style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ]),
                      ),
                    );
                  },
                ),
    );
  }
}
