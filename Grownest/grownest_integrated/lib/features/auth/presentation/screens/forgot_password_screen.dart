import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/auth_notifier.dart';
import 'reset_code_screen.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _inputController = TextEditingController();
  bool _isLoading = false;
  bool _notFound = false; // ✅ turns input red when account not found

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  // ===== SEND CODE =====
  Future<void> _sendCode() async {
    final input = _inputController.text.trim();
    if (input.isEmpty) {
      _showMsg('Veuillez saisir votre email ou téléphone');
      return;
    }

    setState(() => _isLoading = true);

    final result = await ref
        .read(authNotifierProvider.notifier)
        .sendResetCode(input);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result == null) {
      setState(() => _notFound = true);
      _showMsg('Aucun compte trouvé avec cet email/téléphone');
      return;
    }

    // ✅ 'code' not passed — authService stored the hash internally
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResetCodeScreen(
          userId:      result['userId']  as String,
          contact:     result['contact'] as String,
          contactType: result['type']    as String,
        ),
      ),
    );
  }

  void _showMsg(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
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
                  // ── Back Button ──────────────────────────
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.white,
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Icon(Icons.arrow_back_ios_new,
                            color: Color(0xFF2E7D32), size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // ── Icon ────────────────────────────────
                  const Icon(Icons.lock_reset, size: 80, color: Colors.white),
                  const SizedBox(height: 16),
                  const Text(
                    'Mot de passe oublié ?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Entrez votre email ou téléphone\npour recevoir un code de réinitialisation.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 36),

                  // ── Card ────────────────────────────────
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
                        // ── Input ────────────────────────
                        TextField(
                          controller: _inputController,
                          keyboardType: TextInputType.emailAddress,
                          onChanged: (_) {
                            if (_notFound) setState(() => _notFound = false);
                          },
                          style: TextStyle(
                            color: _notFound ? Colors.red : Colors.black87,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Email ou Téléphone',
                            labelStyle: TextStyle(
                              color: _notFound
                                  ? Colors.red
                                  : const Color(0xFF2E7D32),
                            ),
                            prefixIcon: Icon(Icons.contact_mail_outlined,
                                color: _notFound
                                    ? Colors.red
                                    : const Color(0xFF2E7D32)),
                            filled: true,
                            fillColor: _notFound
                                ? Colors.red.shade50
                                : Colors.grey.shade100,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: _notFound
                                    ? Colors.red
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: BorderSide(
                                color: _notFound
                                    ? Colors.red
                                    : const Color(0xFF2E7D32),
                                width: 2,
                              ),
                            ),
                          ),
                        ),
                        // ── Not found message ─────────────
                        if (_notFound) ...[
                          const SizedBox(height: 8),
                          const Text(
                            'Aucun compte trouvé avec cet email/téléphone.',
                            style: TextStyle(color: Colors.red, fontSize: 12),
                          ),
                        ],
                        const SizedBox(height: 28),

                        // ── Button ───────────────────────
                        SizedBox(
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _sendCode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7D32),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text(
                                    'Envoyer le code',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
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
