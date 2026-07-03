import 'package:flutter/material.dart';
import '../../domain/entities/alert.dart';

class PerteDetailsScreen extends StatelessWidget {
  final AlertEntity perte;

  const PerteDetailsScreen({super.key, required this.perte});

  String _safeText(dynamic value, {String fallback = '-'}) {
    if (value == null) return fallback;
    final str = value.toString().trim();
    if (str.isEmpty || str.toLowerCase() == 'null') return fallback;
    return str;
  }

  String _safeNumber(dynamic value) {
    if (value == null) return '0';
    double? number;
    if (value is num) {
      number = value.toDouble();
    } else {
      number = double.tryParse(value.toString());
    }
    if (number == null) return '0';
    if (number % 1 == 0) return number.toInt().toString();
    return number.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails perte'),
        backgroundColor: Colors.red,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lot: ${_safeText(perte.lot)}',
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text('Cause: ${_safeText(perte.reason)}'),
            const SizedBox(height: 10),
            Text('Nombre: ${_safeNumber(perte.number)}'),
            const SizedBox(height: 10),
            Text('Date: ${_safeText(perte.date)}'),
            const SizedBox(height: 30),
            const Text(
              'Causes possibles:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 10),
            const Text('• Maladie'),
            const Text('• Chaleur'),
            const Text("• Manque d'alimentation"),
            const Text("• Eau insuffisante"),
            const Text('• Mauvaise ventilation'),
          ],
        ),
      ),
    );
  }
}
