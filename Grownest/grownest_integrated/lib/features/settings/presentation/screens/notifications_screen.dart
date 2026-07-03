import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/settings_notifier.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications'), backgroundColor: Colors.green),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFF3B0), Color(0xFFFFD54F), Color(0xFF81C784)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            children: [
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 3,
                child: SwitchListTile(
                  title: const Text('Push Notifications'),
                  value: settings.pushNotif,
                  activeColor: Colors.green,
                  onChanged: (v) =>
                      ref.read(settingsNotifierProvider.notifier).setPushNotif(v),
                ),
              ),
              const SizedBox(height: 10),
              Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                elevation: 3,
                child: SwitchListTile(
                  title: const Text('Email Notifications'),
                  value: settings.emailNotif,
                  activeColor: Colors.green,
                  onChanged: (v) =>
                      ref.read(settingsNotifierProvider.notifier).setEmailNotif(v),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
