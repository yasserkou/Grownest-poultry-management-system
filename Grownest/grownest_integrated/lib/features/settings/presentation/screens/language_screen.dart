import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../app/app.dart';
import '../state/settings_notifier.dart';

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  Future<void> _changeLang(WidgetRef ref, BuildContext context, String lang) async {
    await ref.read(settingsNotifierProvider.notifier).setLang(lang);
    if (context.mounted) MyApp.setLocale(context, Locale(lang));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsNotifierProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Language'), backgroundColor: Colors.green),
      body: ListView(children: [
        RadioListTile<String>(
          title: const Text('English'),
          value: 'en',
          groupValue: settings.language,
          activeColor: Colors.green,
          onChanged: (v) => _changeLang(ref, context, v!),
        ),
        RadioListTile<String>(
          title: const Text('Français'),
          value: 'fr',
          groupValue: settings.language,
          activeColor: Colors.green,
          onChanged: (v) => _changeLang(ref, context, v!),
        ),
        RadioListTile<String>(
          title: const Text('العربية'),
          value: 'ar',
          groupValue: settings.language,
          activeColor: Colors.green,
          onChanged: (v) => _changeLang(ref, context, v!),
        ),
      ]),
    );
  }
}
