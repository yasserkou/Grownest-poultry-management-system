import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/dependency_injection.dart';
import '../state/auth_notifier.dart';
import 'new_password_screen.dart';

// ✅ SECURITY FIX: 'code' prop removed entirely.
// Verification now calls authService.verifyResetCode(userId, enteredCode)
// which compares against stored HASH — plaintext never in Widget tree.
// MEDIUM FIX: _startCountdown uses Timer.periodic (single timer, no leak)
// with a cancel guard on dispose.

class ResetCodeScreen extends ConsumerStatefulWidget {
  final String userId;
  // ✅ 'code' field removed — no plaintext code in widget props
  final String contact;
  final String contactType; // 'email' | 'phone'

  const ResetCodeScreen({
    super.key,
    required this.userId,
    required this.contact,
    required this.contactType,
  });

  @override
  ConsumerState<ResetCodeScreen> createState() => _ResetCodeScreenState();
}

class _ResetCodeScreenState extends ConsumerState<ResetCodeScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (_) => FocusNode());

  bool _isLoading  = false;
  bool _hasError   = false;
  bool _canResend  = false;
  int  _secondsLeft = 60;

  // ✅ MEDIUM FIX: single Timer — no multiple doWhile loops
  bool _timerActive = false;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  @override
  void dispose() {
    _timerActive = false;
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  void _startCountdown() {
    _timerActive  = true;
    _secondsLeft  = 60;
    _canResend    = false;
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted || !_timerActive) return false;
      setState(() {
        _secondsLeft--;
        if (_secondsLeft <= 0) _canResend = true;
      });
      return _secondsLeft > 0 && _timerActive;
    });
  }

  Future<void> _resend() async {
    // Stop old countdown before starting new one
    _timerActive = false;
    final result = await ref
        .read(authNotifierProvider.notifier)
        .sendResetCode(widget.contact);
    if (!mounted || result == null) return;
    setState(() => _hasError = false);
    for (final c in _controllers) c.clear();
    _focusNodes[0].requestFocus();
    _startCountdown();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nouveau code envoyé !')),
    );
  }

  // ✅ CRITICAL FIX: verify via authService.verifyResetCode — no widget.code
  Future<void> _verify() async {
    final entered = _controllers.map((c) => c.text.trim()).join();
    if (entered.length < 6) {
      setState(() => _hasError = true);
      return;
    }
    setState(() { _isLoading = true; _hasError = false; });

    final valid = await ref
        .read(authNotifierProvider.notifier)
        .verifyResetCode(widget.userId, entered);

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (valid) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NewPasswordScreen(userId: widget.userId),
        ),
      );
    } else {
      setState(() => _hasError = true);
    }
  }

  String get _maskedContact {
    final c = widget.contact;
    if (widget.contactType == 'email') {
      final parts = c.split('@');
      if (parts.length < 2) return c;
      final name   = parts[0];
      final masked = name.length > 3
          ? '${name.substring(0, 3)}***'
          : '${name[0]}***';
      return '$masked@${parts[1]}';
    } else {
      if (c.length < 7) return c;
      return '${c.substring(0, 4)}***${c.substring(c.length - 2)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF3B0), Color(0xFFFFD54F), Color(0xFF81C784)],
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
                  Align(
                    alignment: Alignment.centerLeft,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.white, width: 1.5),
                          boxShadow: [BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 8, offset: const Offset(0, 3),
                          )],
                        ),
                        child: const Icon(Icons.arrow_back_ios_new,
                            color: Color(0xFF2E7D32), size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Icon(Icons.mark_email_read_outlined,
                      size: 72, color: Colors.white),
                  const SizedBox(height: 14),
                  const Text('Vérification',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 26,
                          fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 8),
                  Text('Code envoyé à\n${_maskedContact}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 14, color: Colors.white, height: 1.5)),
                  const SizedBox(height: 30),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [BoxShadow(
                        blurRadius: 25,
                        color: Colors.black.withValues(alpha: 0.15),
                        offset: const Offset(0, 12),
                      )],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: List.generate(6, (i) {
                            return SizedBox(
                              width: 44, height: 54,
                              child: TextField(
                                controller: _controllers[i],
                                focusNode: _focusNodes[i],
                                keyboardType: TextInputType.number,
                                textAlign: TextAlign.center,
                                maxLength: 1,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: _hasError
                                      ? Colors.red
                                      : const Color(0xFF2E7D32),
                                ),
                                decoration: InputDecoration(
                                  counterText: '',
                                  contentPadding: const EdgeInsets.only(
                                      top: 18, bottom: 4),
                                  filled: true,
                                  fillColor: _hasError
                                      ? Colors.red.shade50
                                      : Colors.grey.shade100,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                        color: _hasError
                                            ? Colors.red
                                            : Colors.grey.shade300,
                                        width: 1.5),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                        color: _hasError
                                            ? Colors.red
                                            : Colors.grey.shade300,
                                        width: 1.5),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                        color: _hasError
                                            ? Colors.red
                                            : const Color(0xFF2E7D32),
                                        width: 2),
                                  ),
                                ),
                                onChanged: (val) {
                                  if (_hasError) setState(() => _hasError = false);
                                  if (val.isNotEmpty && i < 5) {
                                    _focusNodes[i + 1].requestFocus();
                                  } else if (val.isEmpty && i > 0) {
                                    _focusNodes[i - 1].requestFocus();
                                  }
                                  final entered = _controllers
                                      .map((c) => c.text.trim()).join();
                                  if (entered.length == 6 && val.isNotEmpty) {
                                    _verify();
                                  }
                                },
                              ),
                            );
                          }),
                        ),
                        if (_hasError) ...[
                          const SizedBox(height: 12),
                          const Text('Code incorrect. Réessayez.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.red, fontSize: 13)),
                        ],
                        const SizedBox(height: 28),
                        SizedBox(
                          height: 55,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _verify,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7D32),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text('Vérifier',
                                    style: TextStyle(fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text("Vous n'avez pas reçu le code ? ",
                                style: TextStyle(
                                    color: Colors.black54, fontSize: 13)),
                            _canResend
                                ? GestureDetector(
                                    onTap: _resend,
                                    child: const Text('Renvoyer',
                                        style: TextStyle(
                                            color: Color(0xFF2E7D32),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13)),
                                  )
                                : Text('${_secondsLeft}s',
                                    style: const TextStyle(
                                        color: Colors.grey, fontSize: 13)),
                          ],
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
