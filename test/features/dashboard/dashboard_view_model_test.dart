import 'package:flutter_test/flutter_test.dart';
import 'package:ngoen_por_mai/data/models/debt_payment.dart';
import 'package:ngoen_por_mai/features/dashboard/dashboard_view_model.dart';

void main() {
  group('DashboardViewModel', () {
    const payments = [
      DebtPayment(
        id: 'paid',
        name: 'Paid debt',
        amount: 1000,
        dueDay: 12,
        status: PaymentStatus.paid,
        category: 'Test',
      ),
      DebtPayment(
        id: 'unpaid',
        name: 'Unpaid debt',
        amount: 2500,
        dueDay: 4,
        status: PaymentStatus.unpaid,
        category: 'Test',
      ),
      DebtPayment(
        id: 'upcoming',
        name: 'Upcoming debt',
        amount: 1500,
        dueDay: 20,
        status: PaymentStatus.upcoming,
        category: 'Test',
      ),
      DebtPayment(
        id: 'overdue',
        name: 'Overdue debt',
        amount: 500,
        dueDay: 1,
        status: PaymentStatus.overdue,
        category: 'Test',
      ),
    ];

    test('calculates monthly totals and remaining income', () {
      const viewModel = DashboardViewModel(
        income: 10000,
        debtPayments: payments,
      );

      expect(viewModel.totalDebt, 5500);
      expect(viewModel.paidAmount, 1000);
      expect(viewModel.unpaidAmount, 2500);
      expect(viewModel.overdueAmount, 500);
      expect(viewModel.outstandingAmount, 4500);
      expect(viewModel.remainingAmount, 4500);
    });

    test('sorts upcoming payments by due day without mutating source data', () {
      const viewModel = DashboardViewModel(
        income: 10000,
        debtPayments: payments,
      );

      expect(viewModel.upcomingPayments.map((payment) => payment.id), [
        'overdue',
        'unpaid',
        'paid',
        'upcoming',
      ]);
      expect(payments.map((payment) => payment.id), [
        'paid',
        'unpaid',
        'upcoming',
        'overdue',
      ]);
    });
  });
}
