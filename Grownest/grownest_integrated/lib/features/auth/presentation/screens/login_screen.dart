import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/dependency_injection.dart';
import '../../../dashboard/presentation/screens/farmer_dashboard.dart';
import '../../../market/presentation/screens/buyer_home_screen.dart';
import '../../../poulets/presentation/state/poulet_notifier.dart';
import '../../../transactions/presentation/state/finance_notifier.dart';
import '../../../transactions/presentation/state/employees_notifier.dart';
import '../../../transactions/presentation/state/factures_notifier.dart';
import '../../../transactions/presentation/state/ventes_notifier.dart';
import '../../../alerts/presentation/state/alerts_notifier.dart';
import '../../../vaccins/presentation/state/vaccins_notifier.dart';
import '../../../market/presentation/state/market_notifier.dart';
import '../../../settings/presentation/state/settings_notifier.dart';
import '../../../../navigation/bottom_navigation.dart';
import '../state/auth_notifier.dart';
import '../state/auth_state.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import 'pending_approval_screen.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _inputController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _hidePassword = true;
  bool _hasError = false;

  @override
  void dispose() {
    _inputController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final input = _inputController.text.trim();
    final password = _passwordController.text.trim();

    if (input.isEmpty || password.isEmpty) {
      _showError('Veuillez saisir email/téléphone et mot de passe');
      return;
    }

    setState(() => _hasError = false);

    final success =
        await ref.read(authNotifierProvider.notifier).login(input, password);

    if (!mounted) return;

    if (!success) {
      setState(() => _hasError = true);
      _showError('Email/téléphone ou mot de passe incorrect');
      return;
    }

    // ── Reset ALL notifiers for new user session ─────────────
    // Invalidate employees DS cache (no static call — use provider)
    ref.read(employeesLocalDsProvider).invalidateCache();

    ref.read(alertsNotifierProvider.notifier).resetForNewUser();
    ref.read(pouletNotifierProvider.notifier).resetForNewUser();
    ref.read(vaccinsNotifierProvider.notifier).resetForNewUser();
    ref.read(marketNotifierProvider.notifier).resetForNewUser();
    ref.read(employeesNotifierProvider.notifier).resetForNewUser();
    ref.read(settingsNotifierProvider.notifier).resetForNewUser();

    // Factures: sync user cache (awaited with guard)
    try {
      await ref.read(facturesLocalDsProvider).syncUser();
    } catch (_) {}
    ref.invalidate(facturesNotifierProvider);
    ref.invalidate(ventesNotifierProvider);

    // Finance: reload for new user (stateless DS reads per-user key)
    await ref.read(financeNotifierProvider.notifier).resetForNewUser();
    if (!mounted) return;

    final user = ref.read(authNotifierProvider).user;

    // Éleveur non encore approuvé → écran d'attente
    if (user?.isPendingApproval == true) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const PendingApprovalScreen()),
        (route) => false,
      );
      return;
    }

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => user?.isEleveur == true
            ? const Scaffold(
                body: FarmerDashboard(),
                bottomNavigationBar: BottomNavigation(),
              )
            : const BuyerHomeScreen(),
      ),
      (route) => false,
    );
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon:
          Icon(icon, color: _hasError ? Colors.red : Colors.green),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: _hasError ? Colors.red : Colors.green,
          width: 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(
      authNotifierProvider.select((s) => s.isLoading),
    );

    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFFFFF3B0),
              Color(0xFFFFD54F),
              Color(0xFF81C784),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 20),
                      const Icon(Icons.egg_alt, size: 80, color: Colors.white),
                      const SizedBox(height: 10),
                      const Text(
                        'GrowNest',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 25,
                              color: Colors.black.withValues(alpha: 0.15),
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            TextField(
                              controller: _inputController,
                              decoration: _inputStyle(
                                  'Email ou Téléphone', Icons.person),
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              controller: _passwordController,
                              obscureText: _hidePassword,
                              decoration: _inputStyle(
                                      'Mot de passe', Icons.lock)
                                  .copyWith(
                                suffixIcon: IconButton(
                                  icon: Icon(_hidePassword
                                      ? Icons.visibility_off
                                      : Icons.visibility),
                                  onPressed: () => setState(() =>
                                      _hidePassword = !_hidePassword),
                                ),
                              ),
                            ),
                            if (_hasError)
                              const Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: Text(
                                  'Identifiants incorrects. Réessayez.',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            const SizedBox(height: 30),
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : _login,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor:
                                      const Color(0xFF2E7D32),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(16),
                                  ),
                                ),
                                child: isLoading
                                    ? const CircularProgressIndicator(
                                        color: Colors.white)
                                    : const Text(
                                        'Connexion',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const ForgotPasswordScreen(),
                                ),
                              ),
                              child: const Text(
                                'Mot de passe oublié ?',
                                style: TextStyle(
                                  color: Color(0xFF2E7D32),
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                            Row(
                             mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                   "Pas de compte ? ",
                                    style: TextStyle(
                                    color: Colors.black87,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                               ),
                      Flexible(
                       child: GestureDetector(
                        onTap: () => Navigator.push(
                         context,
                           MaterialPageRoute(builder: (_) => const RegisterScreen()),
                         ),
                       child: const Text(
                                 'Créer un compte',
                                  maxLines: 1,
                                  softWrap: false,
                                  overflow: TextOverflow.fade,
                                  style: TextStyle(
                                  color: Color(0xFF2E7D32),
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  ),
                               ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}