import '../../data/models/debt.dart';
import '../../data/models/debt_type.dart' show DueRule;
import '../../data/models/payment_status.dart';

class PaymentStatusResolver {
  const PaymentStatusResolver._();

  static PaymentStatus resolve({
    required Debt debt,
    required PaymentStatus storedStatus,
    DateTime? referenceDate,
  }) {
    if (storedStatus == PaymentStatus.paid) {
      return PaymentStatus.paid;
    }

    final today = referenceDate ?? DateTime.now();
    final dueDate = _effectiveDueDate(debt, today);
    final todayDate = DateTime(today.year, today.month, today.day);
    final dueDateOnly = DateTime(dueDate.year, dueDate.month, dueDate.day);

    if (todayDate.isAfter(dueDateOnly)) {
      return PaymentStatus.overdue;
    }

    final daysUntilDue = dueDateOnly.difference(todayDate).inDays;
    if (daysUntilDue <= 3) {
      return PaymentStatus.upcoming;
    }

    return PaymentStatus.unpaid;
  }

  static DateTime _effectiveDueDate(Debt debt, DateTime reference) {
    final lastDay = DateTime(reference.year, reference.month + 1, 0).day;
    final day = debt.dueDay.clamp(1, lastDay);

    return switch (debt.dueRule) {
      DueRule.onDay => DateTime(reference.year, reference.month, day),
      DueRule.beforeDay => DateTime(reference.year, reference.month, day)
          .subtract(const Duration(days: 1)),
    };
  }

  static int calendarDayMarker(Debt debt) {
    return debt.dueDay;
  }
}
