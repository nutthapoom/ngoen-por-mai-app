import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/month_utils.dart';
import '../../domain/repositories/finance_repository.dart';
import '../datasources/local/local_storage.dart';
import '../mock/mock_seed_data.dart';
import '../models/debt.dart';
import '../models/income.dart';
import '../models/payment.dart';

class LocalFinanceRepository implements FinanceRepository {
  LocalFinanceRepository({SharedPreferences? prefs, Uuid? uuid})
    : _uuid = uuid ?? const Uuid(),
      _prefsFuture = prefs != null
          ? Future.value(prefs)
          : SharedPreferences.getInstance();

  final Uuid _uuid;
  final Future<SharedPreferences> _prefsFuture;

  late LocalStorage _storage;
  List<Debt> _debts = [];
  List<Payment> _payments = [];
  Income? _income;
  bool _initialized = false;

  @override
  Future<void> init() async {
    if (_initialized) {
      return;
    }

    final prefs = await _prefsFuture;
    _storage = LocalStorage(prefs);
    await _loadOrSeed();
    _initialized = true;
  }

  Future<void> _loadOrSeed() async {
    final storedDebts = _storage.readDebts();
    final storedPayments = _storage.readPayments();
    final storedIncome = _storage.readIncome();
    final month = MonthUtils.currentMonthKey();

    if (storedDebts == null || storedDebts.isEmpty) {
      _debts = MockSeedData.debts();
      await _storage.writeDebts(_debts.map((d) => d.toJson()).toList());
    } else {
      _debts = storedDebts.map(Debt.fromJson).toList();
    }

    if (storedPayments == null || storedPayments.isEmpty) {
      _payments = MockSeedData.paymentsForMonth(month, _debts);
      await _storage.writePayments(_payments.map((p) => p.toJson()).toList());
    } else {
      _payments = storedPayments.map(Payment.fromJson).toList();
      await _ensureCurrentMonthPayments(month);
    }

    if (storedIncome == null) {
      _income = MockSeedData.defaultIncome();
      await _storage.writeIncome(_income!.toJson());
    } else {
      _income = Income.fromJson(storedIncome);
    }
  }

  Future<void> _ensureCurrentMonthPayments(String month) async {
    final existingDebtIds = _payments
        .where((payment) => payment.month == month)
        .map((payment) => payment.debtId)
        .toSet();

    final missingDebts = _debts
        .where((debt) => debt.active && !existingDebtIds.contains(debt.id))
        .toList();

    if (missingDebts.isEmpty) {
      return;
    }

    final seeded = MockSeedData.paymentsForMonth(month, missingDebts);
    _payments = [..._payments, ...seeded];
    await _persistPayments();
  }

  @override
  Future<List<Debt>> getDebts() async {
    await init();
    return [..._debts]..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Future<Debt?> getDebtById(String id) async {
    await init();
    try {
      return _debts.firstWhere((debt) => debt.id == id);
    } on StateError {
      return null;
    }
  }

  @override
  Future<Debt> saveDebt(Debt debt) async {
    await init();
    final index = _debts.indexWhere((item) => item.id == debt.id);
    if (index >= 0) {
      _debts[index] = debt;
    } else {
      _debts.add(debt);
    }
    await _storage.writeDebts(_debts.map((d) => d.toJson()).toList());
    return debt;
  }

  @override
  Future<void> deleteDebt(String id) async {
    await init();
    _debts.removeWhere((debt) => debt.id == id);
    _payments.removeWhere((payment) => payment.debtId == id);
    await _storage.writeDebts(_debts.map((d) => d.toJson()).toList());
    await _persistPayments();
  }

  @override
  Future<List<Payment>> getPaymentsForMonth(String month) async {
    await init();
    return _payments.where((payment) => payment.month == month).toList();
  }

  @override
  Future<List<Payment>> getAllPayments() async {
    await init();
    return [..._payments];
  }

  @override
  Future<List<Payment>> getPaymentsForDebt(String debtId) async {
    await init();
    return _payments.where((payment) => payment.debtId == debtId).toList()
      ..sort((a, b) => b.month.compareTo(a.month));
  }

  @override
  Future<Payment> savePayment(Payment payment) async {
    await init();
    final index = _payments.indexWhere((item) => item.id == payment.id);
    if (index >= 0) {
      _payments[index] = payment;
    } else {
      _payments.add(payment);
    }
    await _persistPayments();
    return payment;
  }

  @override
  Future<Income?> getIncomeForMonth(String month) async {
    await init();
    if (_income?.month == month) {
      return _income;
    }
    return null;
  }

  @override
  Future<Income> saveIncome(Income income) async {
    await init();
    _income = income;
    await _storage.writeIncome(income.toJson());
    return income;
  }

  Future<void> _persistPayments() async {
    await _storage.writePayments(_payments.map((p) => p.toJson()).toList());
  }

  String generateId() => _uuid.v4();
}
