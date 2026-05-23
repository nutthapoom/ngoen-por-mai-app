import '../models/debt_payment.dart';

class MockDashboardData {
  const MockDashboardData._();

  static const income = 80000;

  static const debtPayments = [
    DebtPayment(
      id: 'net-true',
      name: 'Net True',
      amount: 300,
      dueDay: 4,
      status: PaymentStatus.unpaid,
      category: 'อินเทอร์เน็ต',
    ),
    DebtPayment(
      id: 'ktc-proud',
      name: 'KTC PROUD',
      amount: 1540,
      dueDay: 5,
      status: PaymentStatus.unpaid,
      category: 'บัตรกดเงินสด',
    ),
    DebtPayment(
      id: 'baan-ap',
      name: 'Baan AP',
      amount: 25000,
      dueDay: 5,
      status: PaymentStatus.paid,
      category: 'บ้าน',
    ),
    DebtPayment(
      id: 'ktc-visa',
      name: 'KTC VISA',
      amount: 1500,
      dueDay: 8,
      status: PaymentStatus.unpaid,
      category: 'บัตรเครดิต',
    ),
    DebtPayment(
      id: 'uob-premier',
      name: 'UOB Premier',
      amount: 34829,
      dueDay: 24,
      status: PaymentStatus.upcoming,
      category: 'สินเชื่อ',
    ),
  ];
}
