import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/hangar_entity.dart';
import '../../../../app/dependency_injection.dart';
import '../state/poulet_notifier.dart';
import '../state/breed_types_provider.dart';
import '../state/hangar_notifier.dart';

class AddPouletScreen extends ConsumerStatefulWidget {
  const AddPouletScreen({super.key});

  @override
  ConsumerState<AddPouletScreen> createState() => _AddPouletScreenState();
}

class _AddPouletScreenState extends ConsumerState<AddPouletScreen> {
  final _lotController    = TextEditingController();
  final _nombreController = TextEditingController();
  final _prixController   = TextEditingController();

  DateTime?        _selectedDate;
  bool             _isPressed     = false;
  BreedTypeEntity? _selectedBreed;
  String?          _selectedHangarId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(hangarNotifierProvider.notifier).forceReload();
    });
  }

  @override
  void dispose() {
    _lotController.dispose();
    _nombreController.dispose();
    _prixController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Colors.green,
            onPrimary: Colors.white,
            onSurface: Colors.black87,
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(foregroundColor: Colors.green),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Widget _dropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    required void Function(T?) onChanged,
    required Color fillColor,
    bool hasError = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(12),
        border: hasError
            ? Border.all(color: Colors.red, width: 1.5)
            : Border.all(color: Colors.transparent),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          hint: Text(label,
              style: TextStyle(
                  fontSize: 16,
                  color: hasError ? Colors.red[400] : Colors.black54)),
          icon: const Icon(Icons.arrow_drop_down, color: Colors.black54),
          borderRadius: BorderRadius.circular(12),
          items: items
              .map((t) => DropdownMenuItem<T>(
                    value: t,
                    child: Text(itemLabel(t),
                        style: const TextStyle(fontSize: 16)),
                  ))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _inputField(String label, TextEditingController ctrl,
      Color fillColor, TextInputType type) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      inputFormatters: type == TextInputType.number
          ? [FilteringTextInputFormatter.digitsOnly]
          : null,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: fillColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.green.shade700, width: 2),
        ),
      ),
      style: const TextStyle(fontSize: 16),
    );
  }

  Widget _capacityIndicator(
      String hangarId, HangarNotifier notifier, List<dynamic> allLots) {
    final hangar = ref
        .read(hangarNotifierProvider)
        .hangars
        .firstWhere(
          (h) => h.id == hangarId,
          orElse: () => const HangarEntity(id: '', nom: '', capacite: 0),
        );
    if (hangar.capacite == 0) return const SizedBox.shrink();

    final occupes = notifier.occupesInHangar(hangarId, allLots);
    final libres  = (hangar.capacite - occupes).clamp(0, hangar.capacite);
    final ratio   = (occupes / hangar.capacite).clamp(0.0, 1.0);
    final color   = ratio >= 0.9
        ? Colors.red
        : ratio >= 0.7
            ? Colors.orange
            : Colors.green;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: color.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.shade200),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('Capacité: ${hangar.nom}',
              style: TextStyle(
                  fontSize: 12,
                  color: color.shade800,
                  fontWeight: FontWeight.w600)),
          Text('$occupes / ${hangar.capacite}',
              style: TextStyle(
                  fontSize: 12,
                  color: color.shade700,
                  fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            backgroundColor: color.shade100,
            valueColor: AlwaysStoppedAnimation<Color>(color.shade400),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$libres place${libres != 1 ? 's' : ''} disponible${libres != 1 ? 's' : ''}',
          style: TextStyle(fontSize: 11, color: color.shade700),
        ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width           = MediaQuery.of(context).size.width;
    final breedTypes      = ref.watch(breedTypesProvider);
    final hangars         = ref.watch(hangarNotifierProvider).hangars;
    final allLots         = ref.watch(pouletNotifierProvider).entities;
    final notifier        = ref.read(hangarNotifierProvider.notifier);
    final availableHangars = notifier.availableHangars(allLots);

    // ── Validation state ──────────────────────────────────
    final bool hangarMissing = _selectedHangarId == null;

    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Ajouter un lot'),
        backgroundColor: Colors.green[700],
        elevation: 2,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Nom du lot ───────────────────────────────
              _inputField('Nom du lot', _lotController,
                  Colors.green[50]!, TextInputType.text),
              const SizedBox(height: 15),

              // ── Type de poulet ───────────────────────────
              _dropdown<BreedTypeEntity>(
                label:     'Type de poulet (optionnel)',
                value:     _selectedBreed,
                items:     breedTypes,
                itemLabel: (t) => t.name,
                fillColor: Colors.purple[50]!,
                onChanged: (v) => setState(() => _selectedBreed = v),
              ),
              const SizedBox(height: 15),

              // ════════════════════════════════════════════
              // HANGAR — OBLIGATOIRE
              // ════════════════════════════════════════════
              Row(children: [
                Icon(Icons.warehouse_outlined,
                    size: 16, color: Colors.green[700]),
                const SizedBox(width: 6),
                Text('Hangar *',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.green[800])),
                const SizedBox(width: 4),
                Text('(obligatoire)',
                    style: TextStyle(fontSize: 11, color: Colors.red[400])),
              ]),
              const SizedBox(height: 6),

              // ── Cas : aucun hangar créé ──────────────────
              if (hangars.isEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.amber[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.amber.shade300),
                  ),
                  child: Row(children: [
                    Icon(Icons.warning_amber_rounded,
                        color: Colors.amber[700]),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Aucun hangar disponible.\nRetournez à l\'écran Poulets et créez un hangar avant d\'ajouter un lot.',
                        style: TextStyle(
                            fontSize: 13, color: Colors.amber[900]),
                      ),
                    ),
                  ]),
                )

              // ── Cas : tous les hangars sont pleins ───────
              else if (availableHangars.isEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(children: [
                    Icon(Icons.block, color: Colors.red[700]),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Tous les hangars sont pleins.\nAjoutez un nouveau hangar depuis l\'écran Poulets.',
                        style:
                            TextStyle(fontSize: 13, color: Colors.red[800]),
                      ),
                    ),
                  ]),
                )

              // ── Dropdown hangars disponibles ─────────────
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _dropdown<HangarEntity>(
                      label:     '— Sélectionner un hangar —',
                      value: _selectedHangarId == null
                          ? null
                          : availableHangars.firstWhere(
                              (h) => h.id == _selectedHangarId,
                              orElse: () => availableHangars.first,
                            ),
                      items:     availableHangars,
                      itemLabel: (h) {
                        final libres = notifier.placesLibres(h.id, allLots);
                        return h.capacite > 0
                            ? '${h.nom}  ($libres places / ${h.capacite})'
                            : h.nom;
                      },
                      fillColor: hangarMissing
                          ? Colors.red[50]!
                          : Colors.teal[50]!,
                      hasError:  hangarMissing && _lotController.text.isNotEmpty,
                      onChanged: (h) =>
                          setState(() => _selectedHangarId = h?.id),
                    ),
                    if (_selectedHangarId != null)
                      _capacityIndicator(
                          _selectedHangarId!, notifier, allLots),
                  ],
                ),

              const SizedBox(height: 15),

              // ── Nombre ───────────────────────────────────
              _inputField('Nombre de poulets', _nombreController,
                  Colors.orange[50]!, TextInputType.number),
              const SizedBox(height: 15),

              // ── Prix ─────────────────────────────────────
              _inputField("Prix d'achat (DA)", _prixController,
                  Colors.blue[50]!, TextInputType.number),
              const SizedBox(height: 15),

              // ── Date ─────────────────────────────────────
              Row(children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        vertical: 15, horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.blue[100]!),
                    ),
                    child: Text(
                      _selectedDate == null
                          ? 'Choisir la date'
                          : _selectedDate.toString().split(' ')[0],
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _pickDate,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Date',
                      style: TextStyle(fontSize: 16)),
                ),
              ]),
              const SizedBox(height: 30),

              // ── Bouton Enregistrer ────────────────────────
              SizedBox(
                width: width,
                height: 60,
                child: Listener(
                  onPointerDown: (_) =>
                      setState(() => _isPressed = true),
                  onPointerUp: (_) =>
                      setState(() => _isPressed = false),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: _isPressed
                          ? const LinearGradient(
                              colors: [
                                Color(0xFF43e97b),
                                Color(0xFF38f9d7)
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            )
                          : LinearGradient(colors: [
                              Colors.green[700]!,
                              Colors.green[700]!
                            ]),
                    ),
                    child: ElevatedButton(
                      onPressed: () async {
                        // ── Validation ────────────────────
                        if (_lotController.text.trim().isEmpty ||
                            _nombreController.text.isEmpty ||
                            _prixController.text.isEmpty ||
                            _selectedDate == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text(
                                    'Veuillez remplir tous les champs')),
                          );
                          return;
                        }

                        // ── Hangar obligatoire ────────────
                        if (_selectedHangarId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text(
                                  'Veuillez sélectionner un hangar'),
                              backgroundColor: Colors.red[700],
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }

                        final nombre =
                            int.tryParse(_nombreController.text) ?? 0;

                        // ── Validation capacité ───────────
                        final currentLots =
                            ref.read(pouletNotifierProvider).entities;
                        final canAdd = ref
                            .read(hangarNotifierProvider.notifier)
                            .canAddLot(
                                _selectedHangarId!, nombre, currentLots);

                        if (!canAdd) {
                          final libres = ref
                              .read(hangarNotifierProvider.notifier)
                              .placesLibres(
                                  _selectedHangarId!, currentLots);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                libres > 0
                                    ? 'Capacité insuffisante. Places libres\u00a0: $libres'
                                    : 'Ce hangar est plein.',
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        final jour = DateTime.now()
                            .difference(_selectedDate!)
                            .inDays;

                        final selectedHangar = ref
                            .read(hangarNotifierProvider)
                            .hangars
                            .firstWhere(
                              (h) => h.id == _selectedHangarId,
                              orElse: () => const HangarEntity(
                                  id: '', nom: '', capacite: 0),
                            );

                        final newLot = {
                          'nom':      _lotController.text.trim(),
                          'nombre':   nombre,
                          'prix':     double.tryParse(
                                  _prixController.text) ??
                              0,
                          'date': _selectedDate!
                              .toString()
                              .split(' ')[0],
                          'jour':    jour,
                          'morts':   0,
                          'breed':   _selectedBreed?.name ?? '',
                          'breedId': _selectedBreed?.id,
                          'hangarId':  _selectedHangarId!,
                          'hangarNom': selectedHangar.nom,
                        };

                        await ref
                            .read(pouletNotifierProvider.notifier)
                            .addLot(newLot);

                        if (!mounted) return;
                        Navigator.pop(context, true);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _isPressed
                            ? Colors.transparent
                            : Colors.green[700],
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text(
                        'Enregistrer',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
