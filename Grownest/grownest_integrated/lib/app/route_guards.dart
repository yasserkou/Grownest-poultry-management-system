import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../features/auth/presentation/state/auth_notifier.dart';
import '../features/auth/presentation/state/auth_state.dart';

/// RouteGuard — يستخدم AuthState من Riverpod (async-safe)
class RouteGuard {
  const RouteGuard._();

  /// إذا لم يكن مسجلاً → يرجع إلى login
  static Future<bool> requireAuth(BuildContext context, WidgetRef ref) async {
    final authState = ref.read(authNotifierProvider);
    if (!authState.isAuthenticated) {
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
      }
      return false;
    }
    return true;
  }

  /// إذا كان مسجلاً → يرجع إلى dashboard
  static Future<bool> requireGuest(BuildContext context, WidgetRef ref) async {
    final authState = ref.read(authNotifierProvider);
    if (authState.isAuthenticated) {
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/dashboard', (_) => false);
      }
      return false;
    }
    return true;
  }
}
