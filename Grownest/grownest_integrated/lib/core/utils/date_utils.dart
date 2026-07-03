class AppDateUtils {
  AppDateUtils._();

  static String formatDate(DateTime date) =>
      '${date.day}/${date.month}/${date.year}';

  static String formatDateFromString(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '-';
    try {
      final dt = DateTime.parse(dateStr);
      return formatDate(dt);
    } catch (_) {
      return '-';
    }
  }

  static int daysSince(String? dateStr) {
    if (dateStr == null) return 0;
    try {
      final start = DateTime.parse(dateStr);
      return DateTime.now().difference(start).inDays;
    } catch (_) {
      return 0;
    }
  }
}
