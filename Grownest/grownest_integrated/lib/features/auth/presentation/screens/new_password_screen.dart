import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/auth_notifier.dart';

class NewPasswordScreen extends ConsumerStatefulWidget {
  final String userId;

  const NewPasswordScreen({super.key, required this.userId});

  @override
  ConsumerState<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends ConsumerState<NewPasswordScreen> {
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _hidePassword = true;
  bool _hideConfirm = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // ===== SAVE NEW PASSWORD =====
  Future<void> _save() async {
    final pass = _passwordController.text.trim();
    final confirm = _confirmController.text.trim();

    if (pass.isEmpty || confirm.isEmpty) {
      _showMsg('Remplissez tous les champs');
      return;
    }
    if (pass.length < 6) {
      _showMsg('Minimum 6 caractères');
      return;
    }
    if (pass != confirm) {
      _showMsg('Les mots de passe ne correspondent pas');
      return;
    }

    setState(() => _isLoading = true);

    await ref
        .read(authNotifierProvider.notifier)
        .resetPassword(widget.userId, pass);

    if (!mounted) return;
    setState(() => _isLoading = false);

    // ✅ Pop all screens back to login
    Navigator.of(context).popUntil((route) => route.isFirst);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mot de passe modifié avec succès ! Connectez-vous.'),
        backgroundColor: Color(0xFF2E7D32),
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showMsg(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  InputDecoration _fieldStyle(String label, IconData icon,
      {bool hideToggle = false, VoidCallback? onToggle, bool hidden = true}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: const Color(0xFF2E7D32)),
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF2E7D32), width: 2),
      ),
      suffixIcon: hideToggle
          ? IconButton(
              icon: Icon(hidden ? Icons.visibility_off : Icons.visibility),
              onPressed: onToggle,
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ── Back ──────────────────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),

                  // ── Icon ──────────────────────────────
                  const Icon(Icons.lock_open_rounded,
                      size: 72, color: Colors.white),
                  const SizedBox(height: 14),
                  const Text(
                    'Nouveau mot de passe',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Choisissez un mot de passe fort\nd\'au moins 6 caractères.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14, color: Colors.white, height: 1.5),
                  ),
                  const SizedBox(height: 34),

                  // ── Card ──────────────────────────────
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
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // ── New password ─────────────────
                        TextField(
                          controller: _passwordController,
                          obscureText: _hidePassword,
                          decoration: _fieldStyle(
                            'Nouveau mot de passe',
                            Icons.lock_outline,
                            hideToggle: true,
                            hidden: _hidePassword,
                            onToggle: () =>
                                setState(() => _hidePassword = !_hidePassword),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // ── Confirm ──────────────────────
                        TextField(
                          controller: _confirmController,
                          obscureText: _hideConfirm,
                          decoration: _fieldStyle(
                            'Confirmer le mot de passe',
                            Icons.lock_outline,
                            hideToggle: true,
                            hidden: _hideConfirm,
                            onToggle: () =>
                                setState(() => _hideConfirm = !_hideConfirm),
                          ),
                        ),
                        const SizedBox(height: 28),

                        // ── Save button ──────────────────
                        SizedBox(
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _save,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7D32),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text(
                                    'Enregistrer',
                                    style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
