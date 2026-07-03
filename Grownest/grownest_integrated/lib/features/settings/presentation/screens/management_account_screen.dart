import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/state/auth_notifier.dart';

class ManagementAccountScreen extends ConsumerStatefulWidget {
  const ManagementAccountScreen({super.key});

  @override
  ConsumerState<ManagementAccountScreen> createState() =>
      _ManagementAccountScreenState();
}

class _ManagementAccountScreenState
    extends ConsumerState<ManagementAccountScreen> {
  String _email = '';
  String _phone = '';

  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();

  bool _editingEmail = false;
  bool _editingPhone = false;
  bool _editingPassword = false;
  bool _hideOld = true;
  bool _hideNew = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadUser());
  }

  @override
  void dispose() {
    _emailController.dispose();
    _phoneController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    super.dispose();
  }

  void _loadUser() {
    final user = ref.read(authNotifierProvider).user;
    if (user != null && mounted) {
      setState(() {
        _email = user.email ?? '';
        _phone = user.phone ?? '';
        _emailController.text = _email;
        _phoneController.text = _phone;
      });
    }
  }

  Future<void> _saveChanges() async {
    final user = ref.read(authNotifierProvider).user;
    if (user == null) return;
    try {
      final userMap = <String, dynamic>{
        'id': user.id,
        'name': user.name,
        'type': user.type,
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
      };
      if (_editingPassword && _newPasswordController.text.isNotEmpty) {
        userMap['newPassword'] = _newPasswordController.text.trim();
      }
      await ref.read(authNotifierProvider.notifier).updateUser(userMap);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Account Updated')));
      setState(() {
        _email = _emailController.text;
        _phone = _phoneController.text;
        _editingEmail = false;
        _editingPhone = false;
        _editingPassword = false;
        _oldPasswordController.clear();
        _newPasswordController.clear();
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Error updating account')));
    }
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              blurRadius: 20,
              color: Colors.black.withValues(alpha: 0.1),
              offset: const Offset(0, 8))
        ],
      ),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        title: const Text('Management Account'),
        backgroundColor: const Color(0xFF2E7D32),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFFFF3B0), Color(0xFFFFD54F), Color(0xFF81C784)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: ConstrainedBox(
                  constraints:
                      BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          // ===== EMAIL =====
                          _buildCard(
                            child: Row(
                              children: [
                                Expanded(
                                  child: _editingEmail
                                      ? TextField(
                                          controller: _emailController,
                                          decoration: const InputDecoration(
                                              labelText: 'Email',
                                              border: OutlineInputBorder(),
                                              filled: true,
                                              fillColor: Colors.white70))
                                      : Text(_email,
                                          style: const TextStyle(
                                              fontSize: 16)),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.green),
                                  onPressed: () => setState(
                                      () => _editingEmail = !_editingEmail),
                                ),
                              ],
                            ),
                          ),
                          // ===== PHONE =====
                          _buildCard(
                            child: Row(
                              children: [
                                Expanded(
                                  child: _editingPhone
                                      ? TextField(
                                          controller: _phoneController,
                                          keyboardType: TextInputType.phone,
                                          decoration: const InputDecoration(
                                              labelText: 'Phone',
                                              border: OutlineInputBorder(),
                                              filled: true,
                                              fillColor: Colors.white70))
                                      : Text(_phone,
                                          style: const TextStyle(
                                              fontSize: 16)),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.green),
                                  onPressed: () => setState(
                                      () => _editingPhone = !_editingPhone),
                                ),
                              ],
                            ),
                          ),
                          // ===== PASSWORD =====
                          _buildCard(
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    const Expanded(
                                        child: Text('Password',
                                            style:
                                                TextStyle(fontSize: 16))),
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.green),
                                      onPressed: () => setState(() =>
                                          _editingPassword =
                                              !_editingPassword),
                                    ),
                                  ],
                                ),
                                if (!_editingPassword)
                                  const Padding(
                                    padding: EdgeInsets.only(top: 8),
                                    child: Text('••••••••',
                                        style: TextStyle(fontSize: 16)),
                                  ),
                                if (_editingPassword) ...[
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: _oldPasswordController,
                                    obscureText: _hideOld,
                                    decoration: InputDecoration(
                                      labelText: 'Old Password',
                                      border: const OutlineInputBorder(),
                                      filled: true,
                                      fillColor: Colors.grey.shade100,
                                      suffixIcon: IconButton(
                                        icon: Icon(_hideOld
                                            ? Icons.visibility_off
                                            : Icons.visibility),
                                        onPressed: () => setState(
                                            () => _hideOld = !_hideOld),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  TextField(
                                    controller: _newPasswordController,
                                    obscureText: _hideNew,
                                    decoration: InputDecoration(
                                      labelText: 'New Password',
                                      border: const OutlineInputBorder(),
                                      filled: true,
                                      fillColor: Colors.grey.shade100,
                                      suffixIcon: IconButton(
                                        icon: Icon(_hideNew
                                            ? Icons.visibility_off
                                            : Icons.visibility),
                                        onPressed: () => setState(
                                            () => _hideNew = !_hideNew),
                                      ),
                                    ),
                                  ),
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      onPressed: () {},
                                      child: const Text('Forgot Password?',
                                          style: TextStyle(
                                              color: Color(0xFF2E7D32))),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: double.infinity,
                            height: 55,
                            child: ElevatedButton(
                              onPressed: _saveChanges,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF2E7D32),
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(16)),
                                elevation: 6,
                              ),
                              child: const Text('Save Changes',
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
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
