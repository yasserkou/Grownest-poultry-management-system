import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../../poulets/presentation/state/poulet_notifier.dart';
import '../../../transactions/presentation/state/finance_notifier.dart';

// ✅ FIXED: computed provider — heavy logic runs only when pouletNotifier changes
// ConsumerWidget.build() simply reads the precomputed result.
final _statsProvider = Provider<_StatsResult>((ref) {
  // ✅ typed List<PouletEntity> — no .data?.map Map access
  final entities = ref.watch(pouletNotifierProvider).entities;
  int totalMorts   = 0;
  int totalVivants = 0;
  final Map<DateTime, double> dailyConsumption = {};

  for (final lot in entities) {
    totalMorts   += lot.morts;
    totalVivants += lot.vivants;

    // ✅ typed List<FoodEntity>
    for (final food in lot.foods) {
      if (food.consumed <= 0) continue;
      // foods don't carry date — use lot date as reference
      final raw = DateTime.tryParse(lot.date) ?? DateTime.now();
      final cleanDate = DateTime(raw.year, raw.month, raw.day);
      dailyConsumption.update(
        cleanDate, (v) => v + food.consumed,
        ifAbsent: () => food.consumed,
      );
    }
  }

  final days = dailyConsumption.keys.toList()..sort((a, b) => a.compareTo(b));
  return _StatsResult(
    totalMorts:       totalMorts,
    totalVivants:     totalVivants,
    dailyConsumption: dailyConsumption,
    days:             days,
  );
});

class _StatsResult {
  final int totalMorts;
  final int totalVivants;
  final Map<DateTime, double> dailyConsumption;
  final List<DateTime> days;
  const _StatsResult({
    required this.totalMorts,
    required this.totalVivants,
    required this.dailyConsumption,
    required this.days,
  });
}

class StatistiquesScreen extends ConsumerWidget {
  const StatistiquesScreen({super.key});

  String _formatMoney(double amount) {
    final parts   = amount.toStringAsFixed(2).split('.');
    final integer = parts[0].replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return '$integer.${parts[1]} DA';
  }

  String _formatDate(DateTime date) =>
      "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}";

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pouletState  = ref.watch(pouletNotifierProvider);
    final financeState = ref.watch(financeNotifierProvider);
    // ✅ Only reads precomputed result — no loops in build()
    final stats = ref.watch(_statsProvider);

    if (pouletState.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final lots = pouletState.entities;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.green,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: Colors.green[50],
        appBar: AppBar(
          title: const Text("Statistiques"),
          backgroundColor: Colors.green,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        body: SafeArea(
          child: lots.isEmpty
              ? const Center(child: Text("Aucune donnée"))
              : Padding(
                  padding: const EdgeInsets.all(20),
                  child: ListView(
                    children: [
                      _financeSummaryCard(financeState, _formatMoney),
                      const SizedBox(height: 30),
                      const Text("Pertes",
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 250,
                        child: PieChart(
                          PieChartData(sections: [
                            PieChartSectionData(
                              value: stats.totalVivants.toDouble(),
                              color: Colors.green,
                              title: "Vivants\n${stats.totalVivants}",
                              radius: 80,
                              titleStyle: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                            PieChartSectionData(
                              value: stats.totalMorts.toDouble(),
                              color: Colors.red,
                              title: "Morts\n${stats.totalMorts}",
                              radius: 80,
                              titleStyle: const TextStyle(
                                  color: Colors.white, fontSize: 12),
                            ),
                          ]),
                        ),
                      ),
                      const SizedBox(height: 40),
                      const Text("Consommation d'aliment / jour",
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 300,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: SizedBox(
                            width: stats.days.length * 70,
                            child: BarChart(
                              BarChartData(
                                borderData: FlBorderData(show: false),
                                gridData:   FlGridData(show: false),
                                titlesData: FlTitlesData(
                                  topTitles: AxisTitles(
                                      sideTitles: SideTitles(showTitles: false)),
                                  rightTitles: AxisTitles(
                                      sideTitles: SideTitles(showTitles: false)),
                                  leftTitles: AxisTitles(
                                      sideTitles: SideTitles(
                                          showTitles: true, reservedSize: 35)),
                                  bottomTitles: AxisTitles(
                                    sideTitles: SideTitles(
                                      showTitles: true,
                                      reservedSize: 40,
                                      getTitlesWidget: (value, meta) {
                                        final i = value.toInt();
                                        if (i >= stats.days.length) {
                                          return const SizedBox();
                                        }
                                        return Padding(
                                          padding: const EdgeInsets.only(top: 8),
                                          child: Text(
                                            _formatDate(stats.days[i]),
                                            style: const TextStyle(fontSize: 10),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                barGroups: List.generate(
                                  stats.days.length,
                                  (i) => BarChartGroupData(
                                    x: i,
                                    barRods: [
                                      BarChartRodData(
                                        toY: stats.dailyConsumption[stats.days[i]]!,
                                        width: 16,
                                        color: Colors.orange,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _financeSummaryCard(
      FinanceState financeState, String Function(double) fmt) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
            colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)]),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _financeItem("Revenus",  fmt(financeState.revenue), Colors.white),
          _financeItem("Dépenses", fmt(financeState.loss),    Colors.orange),
          _financeItem(
            "Bénéfice",
            fmt(financeState.profit),
            financeState.profit >= 0 ? Colors.greenAccent : Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _financeItem(String label, String value, Color color) => Column(
    children: [
      Text(value,
          style: TextStyle(color: color, fontWeight: FontWeight.bold)),
      const SizedBox(height: 5),
      Text(label, style: const TextStyle(color: Colors.white70)),
    ],
  );
}
