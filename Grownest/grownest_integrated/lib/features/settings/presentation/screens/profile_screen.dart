import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../auth/presentation/state/auth_notifier.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  final Map<String, String> accountData;
  const ProfileScreen({super.key, required this.accountData});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late TextEditingController _nameController;
  File? _profileImage;
  bool _editingName = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authNotifierProvider).user;
    _nameController = TextEditingController(text: user?.name ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _updateName() async {
    final user = ref.read(authNotifierProvider).user;
    if (user == null) return;
    // Séparer le nom en first_name et last_name pour le backend
    final parts = _nameController.text.trim().split(' ');
    final firstName = parts.isNotEmpty ? parts.first : '';
    final lastName  = parts.length > 1 ? parts.sublist(1).join(' ') : '';

    await ref.read(authNotifierProvider.notifier).updateUser({
      'first_name': firstName,
      'last_name':  lastName,
      if (user.phone != null) 'phone': user.phone,
    });
    if (!mounted) return;
    setState(() => _editingName = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Name Updated')));
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source);
    if (picked != null && mounted) {
      setState(() => _profileImage = File(picked.path));
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.camera_alt),
            title: const Text('Camera'),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo),
            title: const Text('Gallery'),
            onTap: () {
              Navigator.pop(context);
              _pickImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: const Icon(Icons.delete),
            title: const Text('Remove'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _profileImage = null);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildProfileImage() {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.green.shade400, width: 3),
          ),
          child: CircleAvatar(
            radius: 60,
            backgroundColor: Colors.grey.shade200,
            backgroundImage:
                _profileImage != null ? FileImage(_profileImage!) : null,
            child: _profileImage == null
                ? Icon(Icons.person,
                    size: 60, color: Colors.green.shade400)
                : null,
          ),
        ),
        Positioned(
          bottom: 0,
          right: 4,
          child: GestureDetector(
            onTap: _showImageOptions,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.green.shade600,
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: .2),
                      blurRadius: 6)
                ],
              ),
              child: const Icon(Icons.camera_alt,
                  color: Colors.white, size: 18),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String title, String value, IconData icon) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black12,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.green.shade100,
          child: Icon(icon, color: Colors.green.shade700),
        ),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(value),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authNotifierProvider).user;

    if (user == null) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Profile'),
        elevation: 0,
        backgroundColor: Colors.green.shade600,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                _buildProfileImage(),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _editingName
                        ? SizedBox(
                            width: 200,
                            child: TextField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                  border: UnderlineInputBorder()),
                            ),
                          )
                        : Text(user.name,
                            style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold)),
                    IconButton(
                      icon: Icon(
                          _editingName ? Icons.check : Icons.edit),
                      color: Colors.green.shade700,
                      onPressed: () {
                        if (_editingName) {
                          _updateName();
                        } else {
                          setState(() => _editingName = true);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                _buildInfoCard('Email', user.email ?? '', Icons.email),
                _buildInfoCard('Phone', user.phone ?? '', Icons.phone),
                _buildInfoCard(
                    'Account Type', user.type, Icons.person),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
