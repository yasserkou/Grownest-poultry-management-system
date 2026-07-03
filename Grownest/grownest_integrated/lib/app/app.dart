import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/theme/app_theme.dart';
import '../app/app_router.dart';
import '../features/auth/presentation/state/auth_notifier.dart';
import '../features/auth/presentation/state/auth_state.dart';
import '../features/auth/presentation/screens/pending_approval_screen.dart';
import '../features/dashboard/presentation/screens/farmer_dashboard.dart';
import '../features/market/presentation/screens/buyer_home_screen.dart';
import '../navigation/bottom_navigation.dart';

// ─── Locale state ────────────────────────────────────────────
final localeProvider = StateProvider<Locale?>((ref) => null);

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  static void setLocale(BuildContext context, Locale locale) {
    ProviderScope.containerOf(context).read(localeProvider.notifier).state = locale;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GrowNest',
      locale: locale,
      theme: AppTheme.light,
      onGenerateRoute: AppRouter.onGenerateRoute,
      // ── Startup router: vérifie le token JWT ────────────
      home: const _StartupRouter(),
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
          child: child,
        );
      },
    );
  }
}

/// ─────────────────────────────────────────────────────────────
/// _StartupRouter — يتحقق من حالة المصادقة عند البداية
/// ─────────────────────────────────────────────────────────────
/// يعرض splash حتى يتحقق AuthNotifier من الـ JWT token.
/// بعدها يُوجّه تلقائياً:
///   • token صالح + eleveur مُوافق عليه → FarmerDashboard
///   • token صالح + eleveur غير مُوافق → PendingApprovalScreen
///   • token صالح + client/acheteur → BuyerHomeScreen
///   • لا token → LoginScreen
class _StartupRouter extends ConsumerWidget {
  const _StartupRouter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);

    switch (authState.status) {
      // ── Checking token (initial) ────────────────────────
      case AuthStatus.initial:
      case AuthStatus.loading:
        return const _SplashScreen();

      // ── Authenticated ───────────────────────────────────
      case AuthStatus.authenticated:
        final user = authState.user!;

        if (user.isPendingApproval) {
          return const PendingApprovalScreen();
        }
        if (user.isEleveur) {
          return const Scaffold(
            body: FarmerDashboard(),
            bottomNavigationBar: BottomNavigation(),
          );
        }
        return const BuyerHomeScreen();

      // ── Not authenticated / error ───────────────────────
      case AuthStatus.unauthenticated:
      case AuthStatus.error:
        return const _LoginRedirect();
    }
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
    backgroundColor: Color(0xFF1B5E20),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.egg_alt, size: 80, color: Colors.white),
          SizedBox(height: 20),
          Text(
            'GrowNest',
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          SizedBox(height: 40),
          CircularProgressIndicator(color: Colors.white70),
        ],
      ),
    ),
  );
}

class _LoginRedirect extends StatelessWidget {
  const _LoginRedirect();

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
    });
    return const SizedBox.shrink();
  }
}
