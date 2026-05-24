import '../../data/models/debt.dart';
import '../../data/models/income.dart';
import '../../data/models/payment.dart';

abstract class FinanceRepository {
  Future<void> init();

  Future<List<Debt>> getDebts();

  Future<Debt?> getDebtById(String id);

  Future<Debt> saveDebt(Debt debt);

  Future<void> deleteDebt(String id);

  Future<List<Payment>> getPaymentsForMonth(String month);

  Future<List<Payment>> getAllPayments();

  Future<List<Payment>> getPaymentsForDebt(String debtId);

  Future<Payment> savePayment(Payment payment);

  Future<Income?> getIncomeForMonth(String month);

  Future<Income> saveIncome(Income income);
}
