import '../models/debt.dart';
import '../models/income.dart';
import '../models/payment.dart';

/// Abstraction for future Google Sheets sync.
abstract class GoogleSheetsService {
  Future<bool> isConnected();

  Future<void> connect();

  Future<void> disconnect();

  Future<void> pushDebts(List<Debt> debts);

  Future<void> pushPayments(List<Payment> payments);

  Future<void> pushIncome(Income income);

  Future<List<Debt>> pullDebts();

  Future<List<Payment>> pullPayments();
}

/// Mock implementation — no network calls.
class MockGoogleSheetsService implements GoogleSheetsService {
  bool _connected = false;

  @override
  Future<bool> isConnected() async => _connected;

  @override
  Future<void> connect() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _connected = true;
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
  }

  @override
  Future<void> pushDebts(List<Debt> debts) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> pushPayments(List<Payment> payments) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> pushIncome(Income income) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<List<Debt>> pullDebts() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return [];
  }

  @override
  Future<List<Payment>> pullPayments() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return [];
  }
}
