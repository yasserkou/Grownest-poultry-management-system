import 'package:flutter/material.dart';
import '../../domain/entities/alert.dart';

class AlimentationAlertDetailsScreen extends StatelessWidget {
  final AlertEntity alert;

  const AlimentationAlertDetailsScreen({super.key, required this.alert});

  String _safeString(dynamic value, {String fallback = '-'}) {
    if (value == null) return fallback;
    final str = value.toString().trim();
    return str.isEmpty ? fallback : str;
  }

  String _formatQuantity(dynamic q) {
    if (q == null) return '0';
    double? value;
    if (q is num) {
      value = q.toDouble();
    } else {
      value = double.tryParse(q.toString());
    }
    if (value == null) return '0';
    if (value % 1 == 0) return value.toInt().toString();
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails alert'),
        backgroundColor: Colors.red,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Lot: ${_safeString(alert.lot)}',
              style: const TextStyle(
                  fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text('Nom de la nourriture: ${_safeString(alert.food)}'),
            const SizedBox(height: 10),
            Text('Quantité restante: ${_formatQuantity(alert.quantity)} kg'),
            const SizedBox(height: 10),
            Text('Date: ${_safeString(alert.date)}'),
          ],
        ),
      ),
    );
  }
}
