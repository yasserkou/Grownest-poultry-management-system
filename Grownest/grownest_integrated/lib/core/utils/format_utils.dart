class FormatUtils {
  FormatUtils._();

  /// Format money → "1,234.56 DA"
  static String formatMoney(double amount, {int decimals = 2}) {
    final parts = amount.toStringAsFixed(decimals).split('.');
    final integer = parts[0].replaceAllMapped(
        RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
    return decimals > 0 ? '$integer.${parts[1]} DA' : '$integer DA';
  }

  /// Format number with 3 decimals → "1,234.000"
  static String formatNumber(dynamic number) {
    try {
      double value = 0;
      if (number is num) {
        value = number.toDouble();
      } else {
        value = double.tryParse(number.toString()) ?? 0;
      }
      final parts = value.toStringAsFixed(3).split('.');
      final integerPart = parts[0].replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');
      return '$integerPart.${parts[1]}';
    } catch (_) {
      return '0.000';
    }
  }
}
