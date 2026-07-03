import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../state/auth_notifier.dart';

/// ─────────────────────────────────────────────────────────────
/// PendingApprovalScreen
/// تُعرض للـ eleveur الذي سجّل ولكن لم يُوافق عليه الـ admin بعد.
/// Backend يُرجع is_approved: false في CustomUserSerializer.
/// عند طلب /api/tracking/* يُرجع 403 Forbidden.
/// ─────────────────────────────────────────────────────────────
class PendingApprovalScreen extends ConsumerWidget {
  const PendingApprovalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F8E9),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ── Icon ──────────────────────────────────────
              Container(
                width: 120, height: 120,
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.hourglass_empty_rounded,
                  size: 64,
                  color: Color(0xFF2E7D32),
                ),
              ),
              const SizedBox(height: 32),

              // ── Title ─────────────────────────────────────
              const Text(
                'Compte en attente d\'approbation',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B5E20),
                ),
              ),
              const SizedBox(height: 16),

              // ── Description ───────────────────────────────
              const Text(
                'Votre compte éleveur a été créé avec succès.\n\n'
                'Un administrateur doit approuver votre compte avant '
                'que vous puissiez accéder à l\'application.\n\n'
                'Vous recevrez une notification dès l\'approbation.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 48),

              // ── Refresh Button ────────────────────────────
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    // Retenter de charger les données utilisateur
                    // Si is_approved est devenu true → redirect
                    await ref.read(authNotifierProvider.notifier).refreshCurrentUser(context);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text(
                    'Vérifier le statut',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // ── Logout ────────────────────────────────────
              TextButton(
                onPressed: () {
                  ref.read(authNotifierProvider.notifier).logout();
                  Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
                },
                child: const Text(
                  'Se déconnecter',
                  style: TextStyle(color: Colors.red, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
