import 'package:intl/intl.dart';

class MonthUtils {
  const MonthUtils._();

  static String currentMonthKey([DateTime? date]) {
    final target = date ?? DateTime.now();
    return '${target.year}-${target.month.toString().padLeft(2, '0')}';
  }

  static String thaiMonthYear([DateTime? date]) {
    final target = date ?? DateTime.now();
    return DateFormat('MMMM yyyy', 'th').format(target);
  }

  static String thaiMonthLabel(String monthKey) {
    final parts = monthKey.split('-');
    if (parts.length != 2) {
      return monthKey;
    }

    final year = int.tryParse(parts.first);
    final month = int.tryParse(parts.last);
    if (year == null || month == null) {
      return monthKey;
    }

    return DateFormat('MMMM yyyy', 'th').format(DateTime(year, month));
  }
}
