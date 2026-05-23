import 'package:intl/intl.dart';

class MonthUtils {
  const MonthUtils._();

  static const thaiMonthShortLabels = [
    'ม.ค.',
    'ก.พ.',
    'มี.ค.',
    'เม.ย.',
    'พ.ค.',
    'มิ.ย.',
    'ก.ค.',
    'ส.ค.',
    'ก.ย.',
    'ต.ค.',
    'พ.ย.',
    'ธ.ค.',
  ];

  static const thaiMonthLabels = [
    'มกราคม',
    'กุมภาพันธ์',
    'มีนาคม',
    'เมษายน',
    'พฤษภาคม',
    'มิถุนายน',
    'กรกฎาคม',
    'สิงหาคม',
    'กันยายน',
    'ตุลาคม',
    'พฤศจิกายน',
    'ธันวาคม',
  ];

  static String currentMonthKey([DateTime? date]) {
    final target = date ?? DateTime.now();
    return monthKeyFromDate(target);
  }

  static String monthKeyFromDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }

  static String thaiMonthShort(DateTime date) {
    return thaiMonthShortLabels[date.month - 1];
  }

  static List<DateTime> lastNMonths(int count, [DateTime? anchor]) {
    final base = anchor ?? DateTime.now();
    return List.generate(
      count,
      (index) => DateTime(base.year, base.month - (count - 1 - index)),
    );
  }

  /// Months from [from] through [to] (inclusive), newest first.
  static List<DateTime> selectableMonths({
    required DateTime from,
    required DateTime to,
  }) {
    final start = DateTime(from.year, from.month);
    final end = DateTime(to.year, to.month);
    final months = <DateTime>[];
    var cursor = start;

    while (!cursor.isAfter(end)) {
      months.add(cursor);
      cursor = DateTime(cursor.year, cursor.month + 1);
    }

    return months.reversed.toList();
  }

  static int pageCount(int itemCount, int pageSize) {
    if (itemCount == 0 || pageSize <= 0) {
      return 0;
    }
    return (itemCount + pageSize - 1) ~/ pageSize;
  }

  static int pageIndexForMonth(
    List<DateTime> months,
    String monthKey,
    int pageSize,
  ) {
    final index = months.indexWhere(
      (month) => monthKeyFromDate(month) == monthKey,
    );
    if (index < 0) {
      return 0;
    }
    return index ~/ pageSize;
  }

  static List<DateTime> monthsOnPage(
    List<DateTime> months,
    int pageIndex,
    int pageSize,
  ) {
    final start = pageIndex * pageSize;
    if (start >= months.length) {
      return [];
    }
    final end = start + pageSize;
    return months.sublist(start, end > months.length ? months.length : end);
  }

  static String thaiMonthYearCe(DateTime date) {
    return '${thaiMonthLabels[date.month - 1]} ${date.year}';
  }

  static String thaiMonthYearCeLabel(String monthKey) {
    return thaiMonthYearCe(dateFromMonthKey(monthKey));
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

  static DateTime dateFromMonthKey(String monthKey) {
    final parts = monthKey.split('-');
    if (parts.length != 2) {
      return DateTime.now();
    }

    final year = int.tryParse(parts.first);
    final month = int.tryParse(parts.last);
    if (year == null || month == null) {
      return DateTime.now();
    }

    return DateTime(year, month);
  }

  /// Reference date for due/overdue logic when viewing a specific month.
  static DateTime referenceDateForMonth(String monthKey, [DateTime? now]) {
    final clock = now ?? DateTime.now();
    final monthDate = dateFromMonthKey(monthKey);
    final monthStart = DateTime(monthDate.year, monthDate.month);
    final currentMonthStart = DateTime(clock.year, clock.month);

    if (monthStart.year == currentMonthStart.year &&
        monthStart.month == currentMonthStart.month) {
      return clock;
    }

    if (monthStart.isAfter(currentMonthStart)) {
      return monthStart;
    }

    return DateTime(monthDate.year, monthDate.month + 1, 0);
  }
}
