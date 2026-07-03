import '../../../poulets/domain/entities/poulet.dart';
import 'package:flutter/material.dart';

class VenteDetailScreen extends StatefulWidget {
  final PouletEntity lot;
  final int remainingQuantity;

  const VenteDetailScreen({
    super.key,
    required this.lot,
    required this.remainingQuantity,
  });

  @override
  State<VenteDetailScreen> createState() => _VenteDetailScreenState();
}

class _VenteDetailScreenState extends State<VenteDetailScreen> {
  final _quantiteController       = TextEditingController();
  final _poidsVideController      = TextEditingController();
  final _poidsTotalController     = TextEditingController();
  final _bonusController          = TextEditingController();
  final _prixKgController         = TextEditingController();
  final _nombreCaissesController  = TextEditingController();
  late int _quantiteRestante;

  @override
  void initState() {
    super.initState();
    _quantiteRestante = widget.remainingQuantity;
  }

  @override
  void dispose() {
    _quantiteController.dispose();
    _poidsVideController.dispose();
    _poidsTotalController.dispose();
    _bonusController.dispose();
    _prixKgController.dispose();
    _nombreCaissesController.dispose();
    super.dispose();
  }

  int    _parseInt(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;
  double _parseDouble(TextEditingController c) => double.tryParse(c.text.trim()) ?? 0;

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  Future<void> _calculer() async {
    final int quantite = _parseInt(_quantiteController);
    if (quantite <= 0) { _showError('Veuillez entrer une quantité valide'); return; }
    if (quantite > _quantiteRestante) {
      _showError('La quantité ne peut pas dépasser $_quantiteRestante');
      return;
    }

    final double prixKg        = _parseDouble(_prixKgController);
    final double poidsVide     = _parseDouble(_poidsVideController);
    final double poidsTotal    = _parseDouble(_poidsTotalController);
    final int    nombreCaisses = _parseInt(_nombreCaissesController);
    final int    bonusInput    = _parseInt(_bonusController);

    if (nombreCaisses <= 0) { _showError('Le nombre de caisses doit être supérieur à 0'); return; }

    final double poidsNet = poidsTotal - (poidsVide * nombreCaisses);
    if (poidsNet <= 0) { _showError('Le poids net est invalide'); return; }

    final int    bonusQuantite   = bonusInput > quantite ? quantite : bonusInput;
    final int    quantiteNormale = quantite - bonusQuantite;
    final double prixVenteTotal  = poidsNet * prixKg;
    final double prixParPoulet   = quantite > 0 ? prixVenteTotal / quantite : 0;
    final double prixNet         = prixParPoulet * quantiteNormale;
    final double prixBonus       = prixParPoulet * bonusQuantite;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.green[50],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('Résumé de la vente',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Quantité vendue : $quantite'),
            Text(
              'Prix net : ${prixNet.toStringAsFixed(2)} DA',
              style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
            ),
            if (bonusQuantite > 0)
              Text(
                'Bonus : $bonusQuantite → ${prixBonus.toStringAsFixed(2)} DA',
                style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
          ],
        ),
actions: [
  TextButton(
    onPressed: () => Navigator.pop(context, false),
    child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
  ),
  TextButton(
    onPressed: () => Navigator.pop(context, true),
    child: const Text('Confirmer'),
         ),
       ],
      ),
    );

    if (!mounted || confirmed != true) return;
    Navigator.pop(context, {
      'quantity': quantite,
      'bonus':    bonusQuantite,
      'price':    prixNet,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de la vente'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Text(
                "Lot: ${widget.lot.nom}",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              _buildField(_quantiteController,
                  'Quantité à vendre (max $_quantiteRestante)', TextInputType.number),
              const SizedBox(height: 10),
              _buildField(_poidsVideController,
                  'Poids du caisse vide (kg)', TextInputType.number),
              const SizedBox(height: 10),
              _buildField(_nombreCaissesController,
                  'Nombre de caisses', TextInputType.number),
              const SizedBox(height: 10),
              _buildField(_poidsTotalController,
                  'Poids total (caisse + poulets)', TextInputType.number),
              const SizedBox(height: 10),
              _buildField(_bonusController,
                  'Bonus (par poulet vendu)', TextInputType.number),
              const SizedBox(height: 10),
              _buildField(_prixKgController, 'Prix/kg (DA)', TextInputType.number),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: _calculer,
                  child: const Text('Calculer la vente'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(TextEditingController c, String label, TextInputType type) {
    return TextField(
      controller: c,
      keyboardType: type,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
