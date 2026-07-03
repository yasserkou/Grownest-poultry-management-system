import 'package:flutter/material.dart';
import '../features/dashboard/presentation/screens/farmer_dashboard.dart';
import '../features/transactions/presentation/screens/transactions_screen.dart';
import '../features/alerts/presentation/screens/alerts_screen.dart';
import '../features/market/presentation/screens/market_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';

/// ─────────────────────────────────────────────────────────────
/// BottomNavigation — Bottom bar for Farmer (Eleveur) layout
/// ─────────────────────────────────────────────────────────────
/// Used in Scaffold.bottomNavigationBar.
/// Tapping a tab replaces the current route so the full Scaffold
/// (body + bottomBar) is rebuilt with the new tab selected.
/// ─────────────────────────────────────────────────────────────
class BottomNavigation extends StatefulWidget {
  /// Pre-select a tab (0 = Accueil, default)
  final int initialIndex;

  const BottomNavigation({super.key, this.initialIndex = 0});

  @override
  State<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  // ── Tabs ──────────────────────────────────────────────────
  static const _items = [
    BottomNavigationBarItem(icon: Icon(Icons.home_rounded),                    label: 'Accueil'),
    BottomNavigationBarItem(icon: Icon(Icons.account_balance_wallet_rounded),  label: 'Finances'),
    BottomNavigationBarItem(icon: Icon(Icons.notifications_rounded),           label: 'Alertes'),
    BottomNavigationBarItem(icon: Icon(Icons.storefront_rounded),              label: 'Marché'),
    BottomNavigationBarItem(icon: Icon(Icons.settings_rounded),                label: 'Paramètres'),
  ];

  // ── Screens ───────────────────────────────────────────────
  static Widget _screen(int index) {
    switch (index) {
      case 0:  return const FarmerDashboard();
      case 1:  return const GestionScreen();
      case 2:  return const AlertsScreen();
      case 3:  return const MarketScreen();
      case 4:  return const SettingsScreen(accountData: {});
      default: return const FarmerDashboard();
    }
  }

  void _onTap(int index) {
    if (index == _currentIndex) return;
    // Navigate to a new Scaffold with the selected tab
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => Scaffold(
          body: _screen(index),
          bottomNavigationBar: BottomNavigation(initialIndex: index),
        ),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex:         _currentIndex,
      onTap:                _onTap,
      type:                 BottomNavigationBarType.fixed,
      selectedItemColor:    const Color(0xFF1B5E20),
      unselectedItemColor:  Colors.grey,
      backgroundColor:      Colors.white,
      selectedLabelStyle:   const TextStyle(fontWeight: FontWeight.w600, fontSize: 11),
      unselectedLabelStyle: const TextStyle(fontSize: 11),
      elevation:            12,
      items:                _items,
    );
  }
}
