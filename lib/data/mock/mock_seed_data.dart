import 'package:uuid/uuid.dart';

import '../../core/utils/month_utils.dart';
import '../models/debt.dart';
import '../models/debt_type.dart';
import '../models/income.dart';
import '../models/payment.dart';
import '../models/payment_status.dart';

class MockSeedData {
  const MockSeedData._();

  static const _uuid = Uuid();
  static final _now = DateTime.now();
  static final _month = MonthUtils.currentMonthKey(_now);

  static List<Debt> debts() {
    return [
      _debt(
        id: 'net-true',
        name: 'Net True',
        type: DebtType.internet,
        dueDay: 4,
        dueRule: DueRule.onDay,
        amount: 300,
        color: 0xFF3B82F6,
      ),
      _debt(
        id: 'ktc-proud',
        name: 'KTC PROUD',
        type: DebtType.cashCard,
        dueDay: 5,
        dueRule: DueRule.onDay,
        amount: 1540,
        color: 0xFF8B5CF6,
      ),
      _debt(
        id: 'baan-ap',
        name: 'Baan AP',
        type: DebtType.housing,
        dueDay: 5,
        dueRule: DueRule.onDay,
        amount: 25000,
        color: 0xFF22C55E,
      ),
      _debt(
        id: 'ktc-visa',
        name: 'KTC VISA',
        type: DebtType.creditCard,
        dueDay: 8,
        dueRule: DueRule.onDay,
        amount: 1500,
        color: 0xFFF97316,
      ),
      _debt(
        id: 'ktc-mc',
        name: 'KTC MC',
        type: DebtType.creditCard,
        dueDay: 8,
        dueRule: DueRule.onDay,
        amount: 55253,
        color: 0xFFEF4444,
      ),
      _debt(
        id: 'krungsri-visa',
        name: 'Krungsri Visa',
        type: DebtType.creditCard,
        dueDay: 7,
        dueRule: DueRule.beforeDay,
        amount: 11730,
        color: 0xFFF59E0B,
      ),
      _debt(
        id: 'scb-speed-cash',
        name: 'SCB Speed Cash',
        type: DebtType.loan,
        dueDay: 9,
        dueRule: DueRule.beforeDay,
        amount: 105150,
        color: 0xFF6366F1,
      ),
      _debt(
        id: 'first-choice',
        name: 'First Choice',
        type: DebtType.creditCard,
        dueDay: 12,
        dueRule: DueRule.beforeDay,
        amount: 16029,
        color: 0xFF14B8A6,
      ),
      _debt(
        id: 'kbank-visa',
        name: 'K-Bank Visa',
        type: DebtType.creditCard,
        dueDay: 20,
        dueRule: DueRule.beforeDay,
        amount: 6400,
        color: 0xFF0EA5E9,
      ),
      _debt(
        id: 'kbank-blue',
        name: 'K-Bank Blue',
        type: DebtType.creditCard,
        dueDay: 20,
        dueRule: DueRule.beforeDay,
        amount: 5540,
        color: 0xFF2563EB,
      ),
      _debt(
        id: 'ais-net',
        name: 'AIS + Net',
        type: DebtType.utility,
        dueDay: 20,
        dueRule: DueRule.beforeDay,
        amount: 1600,
        color: 0xFF10B981,
      ),
      _debt(
        id: 'uob-premier',
        name: 'UOB Premier',
        type: DebtType.loan,
        dueDay: 24,
        dueRule: DueRule.beforeDay,
        amount: 34829,
        color: 0xFF7C3AED,
      ),
    ];
  }

  static Income defaultIncome() {
    return Income(
      id: _uuid.v4(),
      month: _month,
      amount: 80000,
      note: 'รายได้ประจำเดือน',
      createdAt: _now,
    );
  }

  static List<Payment> paymentsForMonth(String month, List<Debt> debts) {
    final paidIds = {'baan-ap', 'net-true'};

    return debts.map((debt) {
      final isPaid = paidIds.contains(debt.id);
      return Payment(
        id: '${debt.id}-$month',
        debtId: debt.id,
        month: month,
        amount: debt.defaultAmount,
        paidAmount: isPaid ? debt.defaultAmount : 0,
        status: isPaid ? PaymentStatus.paid : PaymentStatus.unpaid,
        paidDate: isPaid ? DateTime(_now.year, _now.month, debt.dueDay) : null,
        paymentMethod: isPaid ? 'โอนเงิน' : null,
        updatedAt: _now,
      );
    }).toList();
  }

  static Debt _debt({
    required String id,
    required String name,
    required DebtType type,
    required int dueDay,
    required DueRule dueRule,
    required double amount,
    required int color,
  }) {
    return Debt(
      id: id,
      name: name,
      type: type,
      dueDay: dueDay,
      dueRule: dueRule,
      defaultAmount: amount,
      color: color,
      active: true,
      createdAt: _now.subtract(const Duration(days: 120)),
    );
  }
}
