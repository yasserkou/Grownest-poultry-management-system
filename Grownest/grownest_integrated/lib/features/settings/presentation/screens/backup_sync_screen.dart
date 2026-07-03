import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/settings_notifier.dart';

class BackupSyncScreen extends ConsumerWidget {
  const BackupSyncScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Backup & Sync'), backgroundColor: Colors.green),
      body: SwitchListTile(
        title: const Text('Auto Backup'),
        value: settings.autoBackup,
        activeColor: Colors.green,
        onChanged: (v) =>
            ref.read(settingsNotifierProvider.notifier).setAutoBackup(v),
      ),
    );
  }
}
