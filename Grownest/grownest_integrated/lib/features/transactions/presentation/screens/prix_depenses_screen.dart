import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/depenses_notifier.dart';

class PrixDepensesScreen extends ConsumerStatefulWidget {
  const PrixDepensesScreen({super.key});

  @override
  ConsumerState<PrixDepensesScreen> createState() => _PrixDepensesScreenState();
}

class _PrixDepensesScreenState extends ConsumerState<PrixDepensesScreen>
    with SingleTickerProviderStateMixin {

  final List<int> _selectedIndexes = [];
  late TabController _tabController;

  // ✅ تم إزالة الأنواع الثلاثة من هنا لكي لا تظهر كـ Tabs مستقلة
  static const _allTypes = [
    'Tous',
    'Machines',
    'Matériel',
    'Vaccins',
    'Autre',
  ];

  String _currentFilter = 'Tous';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _allTypes.length, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() {
          _currentFilter   = _allTypes[_tabController.index];
          _selectedIndexes.clear();
        });
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(depensesNotifierProvider.notifier).load();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Label lisible pour chaque type ───────────────────────
  String _typeLabel(String type) {
    const labels = {
      'alimentation': 'Alimentation',
      'achat_poussin': 'Achat Poussin',
      'salary':        'Salaire',
      'Machines':      'Machines',
      'Matériel':      'Matériel',
      'Vaccins':       'Vaccins',
      'Autre':         'Autre',
    };
    return labels[type] ?? type;
  }

  // ── Couleur par type ──────────────────────────────────────
  Color _typeColor(String type) {
    const colors = {
      'alimentation':  Colors.orange,
      'achat_poussin': Colors.green,
      'salary':        Colors.blue,
      'Machines':      Colors.purple,
      'Matériel':      Colors.teal,
      'Vaccins':       Colors.red,
      'Autre':         Colors.grey,
    };
    return colors[type] ?? Colors.grey;
  }

  IconData _typeIcon(String type) {
    const icons = {
      'alimentation':  Icons.fastfood_outlined,
      'achat_poussin': Icons.egg_alt_outlined,
      'salary':        Icons.people_outline,
      'Machines':      Icons.build_outlined,
      'Matériel':      Icons.inventory_2_outlined,
      'Vaccins':       Icons.vaccines,
      'Autre':         Icons.receipt_long_outlined,
    };
    return icons[type] ?? Icons.receipt_outlined;
  }

  String _formatDate(String? date) {
    if (date == null || date.isEmpty) return '-';
    try {
      final dt = DateTime.tryParse(date);
      if (dt == null) return date;
      return '${dt.day.toString().padLeft(2,'0')}/${dt.month.toString().padLeft(2,'0')}/${dt.year}';
    } catch (_) { return date; }
  }

  Future<void> _deleteSelected(List<DepenseEntity> filtered) async {
    final all = ref.read(depensesNotifierProvider).depenses;
    final realIndexes = _selectedIndexes
        .map((si) => si < filtered.length ? all.indexOf(filtered[si]) : -1)
        .where((i) => i >= 0)
        .toList();

    await ref.read(depensesNotifierProvider.notifier)
        .deleteAtIndexes(realIndexes);
    if (!mounted) return;
    setState(() => _selectedIndexes.clear());
  }

  Future<void> _addManual() async {
    String selectedType = 'Autre';
    final nameCtrl  = TextEditingController();
    final priceCtrl = TextEditingController();
    final qtyCtrl   = TextEditingController();

    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajouter une dépense'),
        content: StatefulBuilder(
          builder: (context, setS) => SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              DropdownButtonFormField<String>(
                value: selectedType,
                decoration: const InputDecoration(labelText: 'Type'),
                items: const [
                  DropdownMenuItem(value: 'Machines',  child: Text('Machines')),
                  DropdownMenuItem(value: 'Matériel',  child: Text('Matériel')),
                  DropdownMenuItem(value: 'Vaccins',   child: Text('Vaccins')),
                  DropdownMenuItem(value: 'Autre',     child: Text('Autre')),
                ],
                onChanged: (v) => setS(() => selectedType = v!),
              ),
              const SizedBox(height: 10),
              TextField(controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Nom')),
              const SizedBox(height: 8),
              TextField(controller: priceCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Prix unitaire (DA)')),
              const SizedBox(height: 8),
              TextField(controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantité (défaut: 1)')),
            ]),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty || priceCtrl.text.trim().isEmpty) return;
              Navigator.pop(ctx, true);
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );

    final name  = nameCtrl.text.trim();
    final price = double.tryParse(priceCtrl.text.trim()) ?? 0;
    final qty   = double.tryParse(qtyCtrl.text.trim()) ?? 1;
    final type  = selectedType;
    nameCtrl.dispose(); priceCtrl.dispose(); qtyCtrl.dispose();

    if (!mounted || ok != true || name.isEmpty) return;

    await ref.read(depensesNotifierProvider.notifier).addDepense({
      'name': name, 'type': type, 'lot': '',
      'price': price, 'quantity': qty,
    });
  }

  @override
  Widget build(BuildContext context) {
    final state      = ref.watch(depensesNotifierProvider);
    final allDeps    = state.depenses;
    final selMode    = _selectedIndexes.isNotEmpty;

    // الفلترة: إذا كان الاختيار 'Tous'، ستظهر كل المصاريف بما فيها التلقائية القادمة من السيستم
    final filtered = _currentFilter == 'Tous'
        ? allDeps
        : allDeps.where((d) => d.type == _currentFilter).toList();

    final totalFiltered = filtered.fold(0.0, (s, d) => s + d.total);

    return Scaffold(
      appBar: AppBar(
        title: selMode
            ? Text('${_selectedIndexes.length} sélectionné(s)')
            : const Text('Dépenses'),
        backgroundColor: Colors.orange,
        actions: [
          if (selMode)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _deleteSelected(filtered),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: _allTypes.map((t) => Tab(
            text: t == 'Tous' ? 'Tous' : _typeLabel(t),
          )).toList(),
        ),
      ),
      floatingActionButton: selMode ? null : FloatingActionButton(
        onPressed: _addManual,
        backgroundColor: Colors.orange,
        child: const Icon(Icons.add),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
        if (filtered.isNotEmpty)
          Container(
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filtered.length} dépense${filtered.length > 1 ? 's' : ''}',
                  style: TextStyle(color: Colors.orange[800],
                      fontSize: 13),
                ),
                Text(
                  'Total: ${totalFiltered.toStringAsFixed(0)} DA',
                  style: TextStyle(
                      color: Colors.orange[800],
                      fontWeight: FontWeight.bold,
                      fontSize: 14),
                ),
              ],
            ),
          ),

        Expanded(
          child: filtered.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.receipt_long_outlined,
                    size: 56, color: Colors.grey[350]),
                const SizedBox(height: 12),
                Text(
                  _currentFilter == 'Tous'
                      ? 'Aucune dépense enregistrée'
                      : 'Aucune dépense de type "${_typeLabel(_currentFilter)}"',
                  style: TextStyle(
                      color: Colors.grey[500], fontSize: 15),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: filtered.length,
            itemBuilder: (context, index) {
              final dep        = filtered[index];
              final isSelected = _selectedIndexes.contains(index);
              final color      = _typeColor(dep.type);

              return GestureDetector(
                onLongPress: () => setState(() {
                  if (!_selectedIndexes.contains(index))
                    _selectedIndexes.add(index);
                }),
                onTap: selMode
                    ? () => setState(() {
                  isSelected
                      ? _selectedIndexes.remove(index)
                      : _selectedIndexes.add(index);
                })
                    : null,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? color.withValues(alpha: 0.1)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: isSelected
                            ? color
                            : Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                          color:
                          Colors.black.withValues(alpha: 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 3)),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 6),
                    leading: CircleAvatar(
                      backgroundColor:
                      color.withValues(alpha: 0.15),
                      child: Icon(_typeIcon(dep.type),
                          color: color, size: 20),
                    ),
                    title: Row(children: [
                      Expanded(
                        child: Text(dep.name,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14)),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _typeLabel(dep.type),
                          style: TextStyle(
                              fontSize: 10,
                              color: color,
                              fontWeight: FontWeight.w600),
                        ),
                      ),
                    ]),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 2),
                        if (dep.lot != null &&
                            dep.lot!.isNotEmpty &&
                            dep.lot != '-')
                          Text('Lot: ${dep.lot}',
                              style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.black54)),
                        Text(
                          'Qté: ${dep.quantity.toStringAsFixed(dep.quantity % 1 == 0 ? 0 : 2)}'
                              '  •  Date: ${_formatDate(dep.date)}',
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black45),
                        ),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${dep.total.toStringAsFixed(0)} DA',
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold,
                              fontSize: 14),
                        ),
                        if (dep.quantity > 1)
                          Text(
                            '${dep.price.toStringAsFixed(0)} × ${dep.quantity.toStringAsFixed(0)}',
                            style: const TextStyle(
                                fontSize: 10,
                                color: Colors.black38),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ]),
    );
  }
}