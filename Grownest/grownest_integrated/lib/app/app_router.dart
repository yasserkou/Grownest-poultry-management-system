import 'package:flutter/material.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/dashboard/presentation/screens/farmer_dashboard.dart';
import '../features/market/presentation/screens/buyer_home_screen.dart';
import '../features/market/presentation/screens/market_screen.dart';
import '../navigation/bottom_navigation.dart';

/// ─── All named routes — single source of truth ───────────
class AppRoutes {
  AppRoutes._();

  static const String login              = '/login';
  static const String register           = '/register';
  static const String dashboard          = '/dashboard';
  static const String poulets            = '/poulets';
  static const String addPoulet          = '/poulets/add';
  static const String cycle              = '/poulets/cycle';
  static const String mortality          = '/poulets/mortality';
  static const String alerts             = '/alerts';
  static const String alimentation       = '/alimentation';
  static const String vaccins            = '/vaccins';
  static const String transactions       = '/transactions';
  static const String ventes             = '/ventes';
  static const String factures           = '/factures';
  static const String employees          = '/employees';
  static const String prixDepenses       = '/prix-depenses';
  static const String market             = '/market';
  static const String statistics         = '/statistics';
  static const String settings           = '/settings';
  static const String profile            = '/settings/profile';
  static const String language           = '/settings/language';
  static const String notifications      = '/settings/notifications';
  static const String privacy            = '/settings/privacy';
  static const String helpSupport        = '/settings/help';
  static const String aboutApp           = '/settings/about';
  static const String backupSync         = '/settings/backup';
  static const String managementAccount  = '/settings/management';
  static const String buyerHome          = '/buyer';
  static const String buyerProfile       = '/buyer/profile';
  static const String addSale            = '/market/add-sale';
  static const String adDetails          = '/market/ad-details';
  static const String favorites          = '/market/favorites';
}

/// ─── Central route generator ──────────────────────────────
class AppRouter {
  AppRouter._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return _fade(const LoginScreen(), settings);

      case AppRoutes.register:
        return _slide(const RegisterScreen(), settings);

      case AppRoutes.dashboard:
        return _fade(
          const Scaffold(
            body: const FarmerDashboard(),
            bottomNavigationBar: BottomNavigation(),
          ),
          settings,
        );

      case AppRoutes.buyerHome:
        return _fade(const BuyerHomeScreen(), settings);

      case AppRoutes.market:
        return _slide(const MarketScreen(), settings);

      default:
        return _fade(const LoginScreen(), settings);
    }
  }

  // ─── Smooth fade transition ───────────────────────────────
  static PageRouteBuilder<T> _fade<T>(Widget page, RouteSettings settings) =>
      PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 250),
      );

  // ─── Slide from right ─────────────────────────────────────
  static PageRouteBuilder<T> _slide<T>(Widget page, RouteSettings settings) =>
      PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, anim, __, child) {
          final tween = Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeInOut));
          return SlideTransition(
              position: anim.drive(tween), child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      );
}
