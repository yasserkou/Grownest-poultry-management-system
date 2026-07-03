import 'package:flutter/material.dart';

class AboutAppScreen extends StatelessWidget {
  const AboutAppScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About App'),
        backgroundColor: Colors.green,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF81C784),
              Color(0xFFFFD54F),
              Color(0xFFFFF3B0),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.of(context).size.height -
                    kToolbarHeight -
                    MediaQuery.of(context).padding.top,
              ),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // ===== LOGO =====
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [
                              Colors.green,
                              Colors.lightGreenAccent
                            ],
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black26,
                              blurRadius: 8,
                              offset: Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Padding(
                          padding: EdgeInsets.all(20),
                          child: Icon(Icons.eco,
                              size: 100, color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'GrowNest',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              offset: Offset(1, 1),
                              blurRadius: 3,
                              color: Colors.black26,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Version 1.0',
                        style: TextStyle(
                            fontSize: 18, color: Colors.white70),
                      ),
                      const SizedBox(height: 20),
                      Card(
                        color: Colors.white.withValues(alpha: 0.2),
                        elevation: 4,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        child: const Padding(
                          padding: EdgeInsets.all(16),
                          child: Text(
                            'Smart Farm Management\nManage your farm, track crops, and optimize resources efficiently.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 16,
                                color: Colors.white,
                                height: 1.4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      const Divider(color: Colors.white70, thickness: 1),
                      const SizedBox(height: 10),
                      const Text(
                        'Developed by: Yasser Koudache',
                        style: TextStyle(
                            color: Colors.white, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Email: support@grownest.com',
                        style: TextStyle(
                            color: Colors.white, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '© 2026 GrowNest. All rights reserved.',
                        style: TextStyle(
                            color: Colors.white70, fontSize: 12),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
