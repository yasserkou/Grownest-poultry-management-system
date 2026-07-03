import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/poulet_notifier.dart';
import '../state/hangar_notifier.dart';
import '../../domain/entities/poulet.dart';
import '../../domain/entities/hangar_entity.dart';
import 'add_poulet_screen.dart';

class PouletsScreen extends ConsumerStatefulWidget {
  final VoidCallback? onUpdate;
  const PouletsScreen({super.key, this.onUpdate});

  @override
  ConsumerState<PouletsScreen> createState() => _PouletsScreenState();
}

class _PouletsScreenState extends ConsumerState<PouletsScreen> {
  final List<int> _selectedIndexes = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(pouletNotifierProvider.notifier).loadLots();
      ref.read(hangarNotifierProvider.notifier).loadHangars();
    });
  }

  String _formatNumber(double n) {
    final parts = n.toStringAsFixed(3).split('.');
    final intPart = parts[0].replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return '$intPart.${parts[1]}';
  }

  Future<void> _deleteSelected(List<PouletEntity> entities) async {
    final sorted = [..._selectedIndexes]..sort((b, a) => a.compareTo(b));
    for (final i in sorted) {
      if (i >= 0 && i < entities.length) {
        await ref.read(pouletNotifierProvider.notifier).removeLot(i);
      }
    }
    if (!mounted) return;
    setState(() => _selectedIndexes.clear());
    widget.onUpdate?.call();
  }

  // ── Dialog ajout hangar : nom + capacite obligatoire ──────
  Future<void> _addHangar() async {
    final nomCtrl      = TextEditingController();
    final capaciteCtrl = TextEditingController();

    final result = await showDialog<({String nom, int capacite})>(
      context: context,
      builder: (dCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(children: [
          Icon(Icons.warehouse_outlined, color: Colors.green[700]),
          const SizedBox(width: 8),
          const Text('Nouveau Hangar'),
        ]),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nomCtrl,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Nom du hangar',
                prefixIcon: const Icon(Icons.label_outline),
                filled: true,
                fillColor: Colors.green[50],
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: capaciteCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                labelText: 'Capacité (nombre de poulets)',
                prefixIcon: const Icon(Icons.numbers_outlined),
                hintText: 'ex: 1000',
                filled: true,
                fillColor: Colors.green[50],
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dCtx),
              child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[700],
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              final nom      = nomCtrl.text.trim();
              final capacite = int.tryParse(capaciteCtrl.text.trim()) ?? 0;
              if (nom.isEmpty || capacite <= 0) return;
              Navigator.pop(dCtx, (nom: nom, capacite: capacite));
            },
            child: const Text('Ajouter', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    nomCtrl.dispose();
    capaciteCtrl.dispose();
    if (!mounted || result == null) return;
    await ref.read(hangarNotifierProvider.notifier).addHangar(result.nom, result.capacite);
  }

  Future<void> _hangarOptions(HangarEntity hangar) async {
    final action = await showDialog<String>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: Text(hangar.nom),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('Supprimer'),
              onTap: () => Navigator.pop(dCtx, 'delete'),
            ),
            ListTile(
              leading: const Icon(Icons.refresh_outlined, color: Colors.orange),
              title: const Text('Vider (clear)'),
              onTap: () => Navigator.pop(dCtx, 'clear'),
            ),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: Colors.blue),
              title: const Text('Renommer'),
              onTap: () => Navigator.pop(dCtx, 'rename'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    if (action == 'delete') {
      await ref.read(hangarNotifierProvider.notifier).removeHangar(hangar.id);
    } else if (action == 'clear') {
      await ref.read(hangarNotifierProvider.notifier).clearHangar(hangar.id);
    } else if (action == 'rename') {
      final ctrl = TextEditingController(text: hangar.nom);
      final String? newNom = await showDialog<String>(
        context: context,
        builder: (dCtx) => AlertDialog(
          title: const Text('Renommer le hangar'),
          content: TextField(
            controller: ctrl,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Nouveau nom'),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(dCtx),
                child: const Text('Annuler')),
            ElevatedButton(
                onPressed: () => Navigator.pop(dCtx, ctrl.text.trim()),
                child: const Text('Renommer')),
          ],
        ),
      );
      ctrl.dispose();
      if (!mounted || newNom == null || newNom.isEmpty) return;
      await ref.read(hangarNotifierProvider.notifier).renameHangar(hangar.id, newNom);
    }
  }

  Widget _lotCard(PouletEntity lot, int index, bool isSelected) {
    return GestureDetector(
      onLongPress: () {
        if (!_selectedIndexes.contains(index)) {
          setState(() => _selectedIndexes.add(index));
        }
      },
      onTap: _selectedIndexes.isNotEmpty
          ? () => setState(() {
                if (isSelected)
                  _selectedIndexes.remove(index);
                else
                  _selectedIndexes.add(index);
              })
          : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green[50] : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isSelected
              ? Border.all(color: Colors.green, width: 2)
              : Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                  color: Colors.green[100],
                  borderRadius: BorderRadius.circular(10)),
              child: const Icon(Icons.agriculture, color: Colors.green, size: 26),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lot.nom,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    if (lot.breed != null && lot.breed!.isNotEmpty)
                      Container(
                        margin: const EdgeInsets.only(top: 3),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.purple[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.purple.shade200),
                        ),
                        child: Text(lot.breed!,
                            style: TextStyle(
                                fontSize: 11, color: Colors.purple[700])),
                      ),
                  ]),
            ),
          ]),
          const SizedBox(height: 10),
          _infoRow(Icons.format_list_numbered, 'Nombre: ${lot.nombre}', Colors.black87),
          const SizedBox(height: 4),
          _infoRow(Icons.attach_money, "Prix d'achat: ${_formatNumber(lot.prix)} DA", Colors.green),
          const SizedBox(height: 4),
          _infoRow(Icons.warning_amber_rounded, 'Morts: ${lot.morts}', Colors.red),
          const SizedBox(height: 4),
          _infoRow(Icons.check_circle_outline, 'Restants: ${lot.restants}', Colors.blue),
          const SizedBox(height: 4),
          _infoRow(Icons.calendar_today_outlined, "Date entrée: ${lot.date}", Colors.grey[600]!),
        ]),
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, Color color) => Row(children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 6),
        Text(text, style: TextStyle(color: color, fontSize: 13)),
      ]);

  Widget _badge(String label, Color bg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
        child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11)),
      );

  Widget _capacityBar(HangarEntity hangar, int occupes) {
    final cap   = hangar.capacite;
    if (cap <= 0) return const SizedBox.shrink();
    final ratio  = (occupes / cap).clamp(0.0, 1.0);
    final libres = (cap - occupes).clamp(0, cap);
    final color  = ratio >= 1.0
        ? Colors.red[400]!
        : ratio >= 0.8
            ? Colors.orange[400]!
            : Colors.green[300]!;
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 2),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 5,
            backgroundColor: Colors.white.withValues(alpha: 0.3),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          '$occupes / $cap poulets  •  $libres libre${libres != 1 ? 's' : ''}',
          style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85), fontSize: 11),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pouletState    = ref.watch(pouletNotifierProvider);
    final hangarState    = ref.watch(hangarNotifierProvider);
    final entities       = pouletState.entities;
    final hangarEntities = hangarState.hangars;
    final selectionMode  = _selectedIndexes.isNotEmpty;
    final notifier       = ref.read(hangarNotifierProvider.notifier);

    final lotsWithoutHangar = entities
        .asMap().entries
        .where((e) => e.value.hangarId == null || e.value.hangarId!.isEmpty)
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: selectionMode
            ? Row(children: [
                const Icon(Icons.check_circle),
                const SizedBox(width: 8),
                Text('${_selectedIndexes.length} sélectionné'),
              ])
            : const Text('Poulets'),
        backgroundColor: Colors.green[700],
        elevation: 2,
        actions: [
          if (selectionMode)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _deleteSelected(entities),
            )
          else
            IconButton(
              tooltip: 'Ajouter un hangar',
              icon: const Icon(Icons.warehouse_outlined),
              onPressed: _addHangar,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          Expanded(
            child: pouletState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : entities.isEmpty && hangarEntities.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.warehouse_outlined,
                                size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 12),
                            Text('Aucun lot ajouté',
                                style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey.shade600)),
                            const SizedBox(height: 8),
                            TextButton.icon(
                              onPressed: _addHangar,
                              icon: const Icon(Icons.add),
                              label: const Text('Créer un hangar'),
                            ),
                          ],
                        ),
                      )
                    : ListView(children: [
                        ...hangarEntities.map((hangar) {
                          final hangarLots = entities.asMap().entries
                              .where((e) => e.value.hangarId == hangar.id)
                              .toList();
                          final occupes = notifier.occupesInHangar(hangar.id, entities);
                          final capacitePleine = hangar.capacite > 0 &&
                              occupes >= hangar.capacite;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              GestureDetector(
                                onTap: () => _hangarOptions(hangar),
                                child: Container(
                                  margin: const EdgeInsets.only(top: 16, bottom: 8),
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    gradient: hangar.isFull || capacitePleine
                                        ? LinearGradient(colors: [
                                            Colors.grey.shade500,
                                            Colors.grey.shade400
                                          ])
                                        : LinearGradient(colors: [
                                            Colors.green[700]!,
                                            Colors.green[500]!
                                          ]),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(children: [
                                        const Icon(Icons.warehouse,
                                            color: Colors.white, size: 20),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(hangar.nom,
                                              style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.bold)),
                                        ),
                                        if (hangar.isFull)
                                          _badge('Vendu',
                                              Colors.white.withValues(alpha: 0.3))
                                        else if (capacitePleine)
                                          _badge('Complet',
                                              Colors.red.withValues(alpha: 0.7))
                                        else
                                          Text(
                                            '${hangarLots.length} lot${hangarLots.length != 1 ? 's' : ''}',
                                            style: TextStyle(
                                                color: Colors.white.withValues(alpha: 0.85),
                                                fontSize: 12),
                                          ),
                                        const SizedBox(width: 6),
                                        Icon(Icons.more_vert,
                                            color: Colors.white.withValues(alpha: 0.7),
                                            size: 18),
                                      ]),
                                      _capacityBar(hangar, occupes),
                                    ],
                                  ),
                                ),
                              ),
                              if (hangarLots.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(left: 8, bottom: 8),
                                  child: Text('Aucun lot dans ce hangar',
                                      style: TextStyle(
                                          color: Colors.grey[500], fontSize: 13)),
                                )
                              else
                                ...hangarLots.map((e) => _lotCard(
                                    e.value, e.key,
                                    _selectedIndexes.contains(e.key))),
                            ],
                          );
                        }),
                        if (lotsWithoutHangar.isNotEmpty) ...[
                          Container(
                            margin: const EdgeInsets.only(top: 16, bottom: 8),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.grey[200],
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(children: [
                              Icon(Icons.inbox_outlined,
                                  color: Colors.grey[600], size: 20),
                              const SizedBox(width: 8),
                              Text('Sans hangar',
                                  style: TextStyle(
                                      color: Colors.grey[700],
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold)),
                            ]),
                          ),
                          ...lotsWithoutHangar.map((e) => _lotCard(
                              e.value, e.key,
                              _selectedIndexes.contains(e.key))),
                        ],
                      ]),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AddPouletScreen()));
                if (!mounted) return;
                setState(() {});
                widget.onUpdate?.call();
              },
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un lot',
                  style: TextStyle(fontSize: 16)),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                backgroundColor: Colors.green[700],
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}
