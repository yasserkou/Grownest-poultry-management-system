import 'package:flutter/material.dart';

class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});

  void _showInfo(BuildContext context, String title, String text) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Text(text, style: const TextStyle(fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK',
                style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(BuildContext context, IconData icon, String title,
      String subtitle, VoidCallback onTap) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF81C784), Color(0xFF66BB6A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ListTile(
        leading: Icon(icon, color: Colors.white, size: 32),
        title: Text(title,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: Colors.white70)),
        trailing: const Icon(Icons.arrow_forward_ios,
            color: Colors.white, size: 16),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Help & Support'),
        backgroundColor: Colors.green,
      ),
      body: SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFFFFF3B0),
                Color(0xFFFFD54F),
                Color(0xFF81C784)
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(vertical: 20),
            children: [
              _buildCard(
                context,
                Icons.question_answer,
                'FAQ',
                'الأسئلة الشائعة حول تربية الدجاج وبيع البيض',
                () => _showInfo(
                  context,
                  'FAQ',
                  '1. كيف أضيف دجاج أو قن؟\n'
                      '2. كيف أتابع إنتاج البيض؟\n'
                      '3. كيف أبيع منتجاتي في السوق؟\n'
                      '4. ماذا أفعل إذا واجهت مشاكل في التطبيق؟',
                ),
              ),
              _buildCard(
                context,
                Icons.email,
                'Contact Support',
                'تواصل معنا عبر البريد الإلكتروني',
                () => _showInfo(
                  context,
                  'Contact Support',
                  'يمكنك التواصل معنا عبر البريد التالي:\nsupport@grownest.com\nسنرد خلال 24 ساعة.',
                ),
              ),
              _buildCard(
                context,
                Icons.bug_report,
                'Report a Problem',
                'أبلغ عن أي مشكلة تواجهها في التطبيق',
                () => _showInfo(
                  context,
                  'Report a Problem',
                  'وصف المشكلة التي تواجهها وسنحاول حلها بسرعة.',
                ),
              ),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'GrowNest - إدارة المزارع الذكية للدجاج والبيض\n© 2026 جميع الحقوق محفوظة',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.grey.shade800, fontSize: 14),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
