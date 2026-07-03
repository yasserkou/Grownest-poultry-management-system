import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/auth_notifier.dart';
import '../state/auth_state.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  String _userType = 'farmer';

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  bool _isValidEmail(String email) =>
      RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);

  Future<void> _register() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final phone = _phoneController.text.trim().replaceAll(' ', '');
    final password = _passwordController.text.trim();
    final confirm = _confirmController.text.trim();

    if (name.isEmpty) { _showError('Entrez votre nom'); return; }
    if (email.isEmpty) {
      _showError('Email requis');
      return;
    }
    if (email.isNotEmpty && !_isValidEmail(email)) {
      _showError('Email invalide');
      return;
    }
    if (password != confirm) {
      _showError('Les mots de passe ne correspondent pas');
      return;
    }
    if (password.length < 6) {
      _showError('Minimum 6 caractères');
      return;
    }

    // Mapper type UI → role backend
    final backendRole = _userType == 'farmer' ? 'eleveur' : 'client';

    if (email.isEmpty) {
      _showError('Email requis pour créer un compte');
      return;
    }

    final userData = <String, dynamic>{
      'email':       email,
      'password':    password,
      're_password': confirm,        // requis par Djoser
      'role':        backendRole,    // 'eleveur' | 'client'
      'name':        name,
      if (phone.isNotEmpty) 'phone': phone,
    };

    final success =
        await ref.read(authNotifierProvider.notifier).register(userData);

    if (!mounted) return;

    if (!success) {
      final errMsg = ref.read(authNotifierProvider).errorMessage;
      _showError(errMsg ?? 'Erreur lors de la création du compte');
      return;
    }

    _nameController.clear();
    _phoneController.clear();
    _emailController.clear();
    _passwordController.clear();
    _confirmController.clear();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Compte créé ! Connectez-vous maintenant.'),
        backgroundColor: Color(0xFF2E7D32),
        duration: Duration(seconds: 3),
      ),
    );
    Navigator.pop(context);
  }

  InputDecoration _inputStyle(String label) => InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        filled: true,
        fillColor: Colors.grey.shade100,
      );

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(
      authNotifierProvider.select((s) => s.isLoading),
    );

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
                  const SizedBox(height: 20),
                  const Icon(Icons.egg_alt, size: 80, color: Colors.white),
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
                        // نوع الحساب
                        DropdownButtonFormField<String>(
                          value: _userType,
                          items: const [
                            DropdownMenuItem(
                                value: 'farmer', child: Text('Éleveur 🐔')),
                            DropdownMenuItem(
                                value: 'buyer', child: Text('Acheteur 🛒')),
                          ],
                          onChanged: (v) =>
                              setState(() => _userType = v!),
                          decoration: _inputStyle("Type de compte"),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _nameController,
                          decoration: _inputStyle('Nom'),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: _inputStyle('Téléphone'),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _emailController,
                          decoration: _inputStyle('Email'),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: _inputStyle('Mot de passe'),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _confirmController,
                          obscureText: true,
                          decoration: _inputStyle('Confirmer mot de passe'),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2E7D32),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            child: isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : const Text(
                                    'Créer un compte',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
