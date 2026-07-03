import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/factures_notifier.dart';
import '../../domain/entities/factures.dart';

class FacturesScreen extends ConsumerStatefulWidget {
  const FacturesScreen({super.key});

  @override
  ConsumerState<FacturesScreen> createState() => _FacturesScreenState();
}

class _FacturesScreenState extends ConsumerState<FacturesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(facturesNotifierProvider.notifier).init();
    });
  }

  String _formatNumber(double n) {
    final parts = n.toStringAsFixed(3).split('.');
    final i = parts[0].replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return '$i.${parts[1]}';
  }

  String _formatDate(String dateStr) {
    try {
      final dt = DateTime.parse(dateStr);
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return '-';
    }
  }

  // ✅ receives typed FactureEntity — no Map
  Future<void> _addFacture(int index, FactureEntity facture) async {
    final ctrl = TextEditingController();
    final double? montant = await showDialog<double>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text("Ajouter facture ${facture.type}"),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Montant (DZD)'),
          keyboardType: TextInputType.number,
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dCtx),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              final m = double.tryParse(ctrl.text.trim()) ?? 0;
              if (m <= 0) return;
              Navigator.pop(dCtx, m);
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (!mounted || montant == null) return;
    await ref.read(facturesNotifierProvider.notifier).addFacture(index, montant);
  }

  @override
  Widget build(BuildContext context) {
    final facturesState = ref.watch(facturesNotifierProvider);
    // ✅ typed List<FactureEntity> — no .facturesMaps
    final factures = facturesState.factures;

    return Scaffold(
      appBar: AppBar(
          title: const Text('Factures'),
          backgroundColor: Colors.purple),
      body: facturesState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: factures.length,
              itemBuilder: (context, index) {
                // ✅ typed FactureEntity
                final facture = factures[index];

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          Expanded(
                            child: Text(facture.type,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold)),
                          ),
                          Text(
                              'Total: ${_formatNumber(facture.total)} DA',
                              style: const TextStyle(
                                  color: Colors.purple,
                                  fontWeight: FontWeight.bold)),
                        ]),
                        // ✅ typed FactureRecord
                        if (facture.history.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          ...facture.history.map((r) => Padding(
                                padding: const EdgeInsets.symmetric(
                                    vertical: 2),
                                child: Row(children: [
                                  Text(_formatDate(r.date),
                                      style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 12)),
                                  const SizedBox(width: 10),
                                  Text('${_formatNumber(r.montant)} DA'),
                                ]),
                              )),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (facture.history.isNotEmpty)
                              TextButton(
                                onPressed: () => ref
                                    .read(facturesNotifierProvider.notifier)
                                    .undoFacture(index),
                                child: const Text('Annuler',
                                    style:
                                        TextStyle(color: Colors.orange)),
                              ),
                            if (facture.history.isNotEmpty)
                              TextButton(
                                onPressed: () => ref
                                    .read(facturesNotifierProvider.notifier)
                                    .resetFacture(index),
                                child: const Text('Reset',
                                    style: TextStyle(color: Colors.red)),
                              ),
                            ElevatedButton.icon(
                              onPressed: () =>
                                  _addFacture(index, facture),
                              icon: const Icon(Icons.add, size: 16),
                              label: const Text('Ajouter'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.purple,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(10)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
