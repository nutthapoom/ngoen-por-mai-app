import 'package:flutter_test/flutter_test.dart';
import 'package:ngoen_por_mai/core/utils/month_utils.dart';

void main() {
  group('MonthUtils.lastNMonths', () {
    test('returns unique month keys for six rolling months', () {
      final months = MonthUtils.lastNMonths(6, DateTime(2026, 5, 23));
      final keys = months.map(MonthUtils.monthKeyFromDate).toList();

      expect(keys, [
        '2025-12',
        '2026-01',
        '2026-02',
        '2026-03',
        '2026-04',
        '2026-05',
      ]);
      expect(keys.toSet().length, 6);
    });

    test('uses Thai short month labels', () {
      expect(MonthUtils.thaiMonthShort(DateTime(2026, 5)), 'พ.ค.');
      expect(MonthUtils.thaiMonthShort(DateTime(2026, 12)), 'ธ.ค.');
    });
  });

  group('MonthUtils.selectableMonths', () {
    test('returns months newest first up to anchor', () {
      final months = MonthUtils.selectableMonths(
        from: DateTime(2026, 3),
        to: DateTime(2026, 5),
      );

      expect(months.map(MonthUtils.monthKeyFromDate).toList(), [
        '2026-05',
        '2026-04',
        '2026-03',
      ]);
    });
  });

  group('MonthUtils.month paging', () {
    test('splits months into pages of ten', () {
      final months = MonthUtils.selectableMonths(
        from: DateTime(2025, 1),
        to: DateTime(2026, 5),
      );

      expect(MonthUtils.pageCount(months.length, 10), 2);
      expect(
        MonthUtils.monthsOnPage(months, 0, 10)
            .map(MonthUtils.monthKeyFromDate)
            .take(2)
            .toList(),
        ['2026-05', '2026-04'],
      );
      expect(MonthUtils.pageIndexForMonth(months, '2025-03', 10), 1);
    });
  });

  group('MonthUtils.thaiMonthYearCe', () {
    test('uses Christian era year', () {
      expect(
        MonthUtils.thaiMonthYearCe(DateTime(2026, 5)),
        'พฤษภาคม 2026',
      );
    });
  });

  group('MonthUtils.referenceDateForMonth', () {
    test('uses today for the current month', () {
      final now = DateTime(2026, 5, 23, 14, 30);

      expect(
        MonthUtils.referenceDateForMonth('2026-05', now),
        now,
      );
    });

    test('uses last day of month for past months', () {
      expect(
        MonthUtils.referenceDateForMonth('2026-04', DateTime(2026, 5, 23)),
        DateTime(2026, 4, 30),
      );
    });
  });
}
