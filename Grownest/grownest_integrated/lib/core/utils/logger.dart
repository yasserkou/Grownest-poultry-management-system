import 'package:flutter/foundation.dart';

class AppLogger {
  AppLogger._();

  static void debug(String msg, [String? tag]) {
    if (kDebugMode) {
      debugPrint('[DEBUG]${tag != null ? '[$tag]' : ''} $msg');
    }
  }

  static void error(String msg, [Object? error, StackTrace? stack]) {
    if (kDebugMode) {
      debugPrint('[ERROR] $msg');
      if (error != null) debugPrint('  → $error');
      if (stack != null) debugPrintStack(stackTrace: stack);
    }
  }

  static void info(String msg) {
    if (kDebugMode) debugPrint('[INFO] $msg');
  }
}
