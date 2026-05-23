import 'debt.dart';
import 'payment.dart';
import 'payment_status.dart';

class DebtWithPayment {
  const DebtWithPayment({required this.debt, required this.payment});

  final Debt debt;
  final Payment payment;

  String get id => debt.id;
  String get name => debt.name;
  double get amount => payment.amount;
  int get dueDay => debt.dueDay;
  PaymentStatus get status => payment.status;
  String get category => debt.type.label;

  String get dueDateText => debt.dueDateLabel;
}
