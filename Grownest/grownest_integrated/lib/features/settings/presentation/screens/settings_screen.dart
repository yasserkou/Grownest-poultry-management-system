import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/screens/login_screen.dart';
import '../../../auth/presentation/state/auth_notifier.dart';
import 'profile_screen.dart';
import 'management_account_screen.dart';
import 'notifications_screen.dart';
import 'privacy_screen.dart';
import 'language_screen.dart';
import 'backup_sync_screen.dart';
import 'help_support_screen.dart';
import 'about_app_screen.dart';

class SettingsScreen extends ConsumerWidget {
  final Map<String, String> accountData;
  const SettingsScreen({super.key, required this.accountData});

  Widget _buildTile(BuildContext context, IconData icon, String title,
      VoidCallback onTap) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: Colors.green),
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.w500)),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authNotifierProvider).user;

    if (user == null) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.green,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 20),
          // ===== USER CARD =====
          Card(
            margin:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: Colors.green,
                child: Icon(Icons.person, color: Colors.white),
              ),
              title: Text(user.name,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(user.type),
            ),
          ),
          const SizedBox(height: 10),
          _buildTile(context, Icons.person, 'Profile', () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) =>
                    ProfileScreen(accountData: accountData),
              ),
            );
          }),
          _buildTile(context, Icons.manage_accounts, 'Management Account',
              () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const ManagementAccountScreen()),
            );
          }),
          _buildTile(context, Icons.notifications, 'Notifications', () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const NotificationsScreen()),
            );
          }),
          _buildTile(context, Icons.privacy_tip, 'Privacy', () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PrivacyScreen()),
            );
          }),
          _buildTile(context, Icons.language, 'Language', () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const LanguageScreen()),
            );
          }),
          _buildTile(context, Icons.backup, 'Backup & Sync', () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const BackupSyncScreen()),
            );
          }),
          _buildTile(context, Icons.help, 'Help & Support', () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => const HelpSupportScreen()),
            );
          }),
          _buildTile(context, Icons.info, 'About App', () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AboutAppScreen()),
            );
          }),
          const SizedBox(height: 20),
          // ===== LOGOUT =====
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            child: ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text('Logout',
                  style: TextStyle(
                      color: Colors.red, fontWeight: FontWeight.bold)),
              onTap: () async {
                await ref.read(authNotifierProvider.notifier).logout();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
