import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/employees_notifier.dart';
import '../../domain/entities/employee.dart';

class EmployeesScreen extends ConsumerStatefulWidget {
  const EmployeesScreen({super.key});

  @override
  ConsumerState<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends ConsumerState<EmployeesScreen> {
  final List<int> _selectedIndexes = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(employeesNotifierProvider.notifier).loadEmployees();
    });
  }

  String _fmt(double n) {
    final p = n.toStringAsFixed(3).split('.');
    final i = p[0].replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return '$i.${p[1]}';
  }

  String _fmtDate(String s) {
    try {
      final d = DateTime.parse(s);
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return s;
    }
  }

  Future<void> _addEmployee() async {
    final nc = TextEditingController();
    final pc = TextEditingController();
    final jc = TextEditingController();

    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text('Ajouter un employé'),
        content: SingleChildScrollView(
          child: Column(children: [
            TextField(controller: nc, decoration: const InputDecoration(labelText: 'Nom')),
            TextField(controller: pc, decoration: const InputDecoration(labelText: 'Prénom')),
            TextField(controller: jc, decoration: const InputDecoration(labelText: 'Métier')),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dCtx, false),
              child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              if (nc.text.isEmpty || pc.text.isEmpty || jc.text.isEmpty) return;
              Navigator.pop(dCtx, true);
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
    final nom = nc.text.trim(); final prenom = pc.text.trim(); final metier = jc.text.trim();
    nc.dispose(); pc.dispose(); jc.dispose();
    if (!mounted || ok != true) return;
    await ref.read(employeesNotifierProvider.notifier)
        .addEmployee(nom: nom, prenom: prenom, metier: metier);
  }

  Future<void> _addSalary(int index) async {
    final ctrl = TextEditingController();
    final double? montant = await showDialog<double>(
      context: context,
      builder: (dCtx) => AlertDialog(
        title: const Text("Ajouter Salaire"),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Montant (DZD)'),
          keyboardType: TextInputType.number,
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
    await ref.read(employeesNotifierProvider.notifier).addSalary(index, montant);
  }

  Future<void> _deleteSelected() async {
    await ref.read(employeesNotifierProvider.notifier)
        .removeAtIndexes([..._selectedIndexes]);
    if (!mounted) return;
    setState(() => _selectedIndexes.clear());
  }

  @override
  Widget build(BuildContext context) {
    final empState      = ref.watch(employeesNotifierProvider);
    // ✅ typed List<EmployeeEntity> — no .employeesMaps
    final employees     = empState.employees;
    final selectionMode = _selectedIndexes.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: selectionMode
            ? Row(children: [
                const Icon(Icons.check_circle),
                const SizedBox(width: 8),
                Text('${_selectedIndexes.length} sélectionné'),
              ])
            : const Text('Gestion des employés'),
        backgroundColor: Colors.blue,
        actions: [
          if (selectionMode)
            IconButton(
                icon: const Icon(Icons.delete),
                onPressed: _deleteSelected),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addEmployee,
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
      body: empState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : employees.isEmpty
              ? const Center(child: Text('Aucun employé ajouté.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: employees.length,
                  itemBuilder: (context, index) {
                    // ✅ typed EmployeeEntity
                    final emp        = employees[index];
                    final isSelected = _selectedIndexes.contains(index);

                    return GestureDetector(
                      onLongPress: () {
                        if (_selectedIndexes.isEmpty) {
                          setState(() => _selectedIndexes.add(index));
                        }
                      },
                      onTap: selectionMode
                          ? () => setState(() {
                                if (isSelected)
                                  _selectedIndexes.remove(index);
                                else
                                  _selectedIndexes.add(index);
                              })
                          : null,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 5),
                        child: Card(
                          elevation: isSelected ? 8 : 5,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: isSelected
                                ? const BorderSide(
                                    color: Colors.blue, width: 2)
                                : BorderSide.none,
                          ),
                          color: isSelected ? Colors.blue[50] : Colors.white,
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [
                                  const Icon(Icons.person,
                                      size: 40, color: Colors.blue),
                                  const SizedBox(width: 15),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // ✅ typed entity fields
                                        Text('${emp.nom} ${emp.prenom}',
                                            style: const TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 4),
                                        Text(emp.metier,
                                            style: const TextStyle(
                                                color: Colors.grey,
                                                fontSize: 14)),
                                      ],
                                    ),
                                  ),
                                  Row(children: [
                                    IconButton(
                                      icon: const Icon(Icons.undo,
                                          color: Colors.orange),
                                      onPressed: () => ref
                                          .read(employeesNotifierProvider
                                              .notifier)
                                          .undoSalary(index),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.restart_alt,
                                          color: Colors.red),
                                      onPressed: () => ref
                                          .read(employeesNotifierProvider
                                              .notifier)
                                          .resetSalary(index),
                                    ),
                                  ]),
                                ]),
                                const SizedBox(height: 10),
                                // ✅ typed SalaryRecord list
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: emp.history
                                      .map<Widget>((r) => Padding(
                                            padding:
                                                const EdgeInsets.symmetric(
                                                    vertical: 2),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  '${_fmt(r.montant)} DZD',
                                                  style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 16),
                                                ),
                                                Text(
                                                  'Date: ${_fmtDate(r.date)}',
                                                  style: const TextStyle(
                                                      color: Colors.grey,
                                                      fontSize: 13),
                                                ),
                                              ],
                                            ),
                                          ))
                                      .toList(),
                                ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: FloatingActionButton.small(
                                    heroTag: 'addSalary$index',
                                    onPressed: () => _addSalary(index),
                                    backgroundColor: Colors.green,
                                    child: const Icon(Icons.add, size: 20),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
