import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../poulets/presentation/screens/poulets_screen.dart';
import '../../../alimentation/presentation/screens/alimentation_screen.dart';
import '../../../vaccins/presentation/screens/vaccins_screen.dart';
import '../../../vaccins/presentation/state/vaccins_notifier.dart';
import '../../../alerts/presentation/screens/alerts_screen.dart';
import '../../../poulets/presentation/screens/poulet_mortality_screen.dart';
import '../../../poulets/presentation/screens/cycle_screen.dart';
import '../../../market/presentation/screens/market_screen.dart';
import '../../../transactions/presentation/screens/transactions_screen.dart';
import '../../../poulets/presentation/state/poulet_notifier.dart';
import '../../../poulets/domain/entities/poulet.dart';
import '../../../alerts/presentation/state/alerts_notifier.dart';

// ============================================================
// FARMER DASHBOARD — Pure UI
// ✅ No programme   ✅ No loops on vaccins   ✅ No mutation
// _generateVaccinsIfNeeded → VaccinsNotifier.load()
// _totalVaccins            → vaccinsState.pendingCount
// _totalPoulets            → computed in Notifier getter
// ============================================================

class FarmerDashboard extends ConsumerStatefulWidget {
  const FarmerDashboard({super.key});

  @override
  ConsumerState<FarmerDashboard> createState() => _FarmerDashboardState();
}

class _FarmerDashboardState extends ConsumerState<FarmerDashboard> {
  @override
  void initState() {
    super.initState();
    // ✅ Only inits via Notifiers — no business logic here
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      // alerts — guarded internally (idempotent)
      ref.read(alertsNotifierProvider.notifier).init();
      // vaccins — generates + persists via UseCases internally
      ref.read(vaccinsNotifierProvider.notifier).load();
    });
  }

  // ✅ Display-only helper — no business rule, no vaccin logic
  int _totalVivants(List<PouletEntity> entities) =>
      entities.fold(0, (sum, e) => sum + e.vivants);

  @override
  Widget build(BuildContext context) {
    final pouletState  = ref.watch(pouletNotifierProvider);
    final alertsState  = ref.watch(alertsNotifierProvider);
    // ✅ pendingCount comes from VaccinsNotifier — no loops here
    final vaccinsState = ref.watch(vaccinsNotifierProvider);

    if (pouletState.isLoading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    final lots        = pouletState.entities;
    final alertsCount = alertsState.data?.length ?? 0;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        child: Column(children: [
          const SizedBox(height: 20),

          // ── Stat Cards ──────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _animatedStatCard('Poulets',
                    _totalVivants(lots).toString(),
                    Icons.pets, Colors.orange, screenWidth / 3 - 15),
                _animatedStatCard('Vaccins',
                    // ✅ from VaccinsNotifier.pendingCount — no loops in build()
                    vaccinsState.pendingCount.toString(),
                    Icons.vaccines, Colors.blue, screenWidth / 3 - 15),
                _animatedStatCard('Alerts',
                    alertsCount.toString(),
                    Icons.warning, Colors.red, screenWidth / 3 - 15),
              ],
            ),
          ),
          const SizedBox(height: 30),

          // ── Menu Grid ────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 1.2,
              children: [
                _menuCard(context, 'Poulets', Icons.pets, Colors.orange,
                    () => const PouletsScreen()),
                _menuCard(context, 'Transactions', Icons.point_of_sale,
                    Colors.indigo,
                    () => const GestionScreen()),
                _menuCard(context, "Cycle d'élevage", Icons.timeline,
                    Colors.green,
                    () => const CycleScreen()),
                _menuCard(context, 'Mortalité',
                    Icons.sentiment_very_dissatisfied, Colors.red,
                    () => PouletMortalityScreen(onUpdate: () => setState(() {}))),
                _menuCard(context, 'Vaccins', Icons.vaccines, Colors.blue,
                    () => VaccinsScreen(onUpdate: (_) => setState(() {}))),
                _menuCard(context, 'Alimentation', Icons.grain,
                    Colors.yellow,
                    () => AlimentationScreen(onUpdate: () => setState(() {}))),
                _menuCard(context, 'Alerts', Icons.warning, Colors.red,
                    () => const AlertsScreen()),
                _menuCard(context, 'Marché', Icons.store, Colors.green,
                    () => const MarketScreen()),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ]),
      ),
    );
  }

  Widget _animatedStatCard(String title, String value, IconData icon,
      Color color, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: LinearGradient(colors: [
          color.withValues(alpha: 0.25),
          color.withValues(alpha: 0.08),
        ]),
        boxShadow: [
          BoxShadow(
              color: color.withValues(alpha: 0.2),
              blurRadius: 15,
              offset: const Offset(0, 8)),
        ],
      ),
      child: Column(children: [
        Icon(icon, color: color, size: 38),
        const SizedBox(height: 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value,
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        ),
        const SizedBox(height: 6),
        Text(title,
            style: const TextStyle(
                fontSize: 14, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _menuCard(BuildContext context, String title, IconData icon,
      Color color, Widget Function() pageBuilder) {
    return GestureDetector(
      onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => pageBuilder()))
          .then((_) => setState(() {})),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.withValues(alpha: 0.2),
                blurRadius: 10,
                offset: const Offset(0, 5)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 35, color: color),
            const SizedBox(height: 10),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
