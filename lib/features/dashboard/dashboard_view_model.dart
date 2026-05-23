import '../../data/models/debt_payment.dart';

class DashboardViewModel {
  const DashboardViewModel({required this.income, required this.debtPayments});

  final int income;
  final List<DebtPayment> debtPayments;

  int get totalDebt => _sumPayments(debtPayments);

  int get paidAmount => _sumByStatus(PaymentStatus.paid);

  int get unpaidAmount => _sumByStatus(PaymentStatus.unpaid);

  int get overdueAmount => _sumByStatus(PaymentStatus.overdue);

  int get outstandingAmount => totalDebt - paidAmount;

  int get remainingAmount => income - totalDebt;

  List<DebtPayment> get upcomingPayments {
    final payments = [...debtPayments]
      ..sort((first, second) => first.dueDay.compareTo(second.dueDay));

    return payments;
  }

  int _sumByStatus(PaymentStatus status) {
    return _sumPayments(
      debtPayments.where((payment) => payment.status == status),
    );
  }

  int _sumPayments(Iterable<DebtPayment> payments) {
    return payments
        .fold<double>(0, (total, payment) => total + payment.amount)
        .round();
  }
}
