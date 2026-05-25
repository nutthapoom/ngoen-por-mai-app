import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../core/utils/month_utils.dart';
import '../../core/utils/payment_status_resolver.dart';
import '../../data/models/debt.dart';
import '../../data/models/debt_type.dart';
import '../../data/models/debt_with_payment.dart';
import '../../data/models/income.dart';
import '../../data/models/month_trend_point.dart';
import '../../data/models/payment.dart';
import '../../data/models/payment_status.dart';
import '../../data/repositories/local_finance_repository.dart';
import '../../data/services/google_sheets_service.dart';
import '../../domain/repositories/finance_repository.dart';

enum DebtFilter { all, unpaid, paid, overdue }

class AppProvider extends ChangeNotifier {
  AppProvider(this._repository);

  final FinanceRepository _repository;
  final _uuid = const Uuid();

  bool isLoading = true;
  String? errorMessage;

  List<Debt> debts = [];
  List<Payment> payments = [];
  List<Payment> allPayments = [];
  Income? currentIncome;

  String _selectedMonthKey = MonthUtils.currentMonthKey();

  String get selectedMonth => _selectedMonthKey;

  Future<void> initialize() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _repository.init();
      await refresh();
    } catch (error) {
      errorMessage = 'โหลดข้อมูลไม่สำเร็จ';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    debts = await _repository.getDebts();
    payments = await _repository.getPaymentsForMonth(selectedMonth);
    allPayments = await _repository.getAllPayments();
    currentIncome = await _repository.getIncomeForMonth(selectedMonth);
    notifyListeners();
  }

  Future<void> setSelectedMonth(String monthKey) async {
    if (_selectedMonthKey == monthKey) {
      return;
    }

    _selectedMonthKey = monthKey;
    notifyListeners();
    await refresh();
  }

  List<DebtWithPayment> get activeDebtItems {
    final items = <DebtWithPayment>[];

    final referenceDate = MonthUtils.referenceDateForMonth(selectedMonth);

    for (final debt in debts.where((d) => d.active)) {
      final payment = payments.firstWhere(
        (item) => item.debtId == debt.id,
        orElse: () => Payment(
          id: '${debt.id}-$selectedMonth',
          debtId: debt.id,
          month: selectedMonth,
          amount: debt.defaultAmount,
          status: PaymentStatus.unpaid,
          updatedAt: DateTime.now(),
        ),
      );

      final resolvedStatus = PaymentStatusResolver.resolve(
        debt: debt,
        storedStatus: payment.status,
        referenceDate: referenceDate,
      );

      items.add(
        DebtWithPayment(
          debt: debt,
          payment: payment.copyWith(status: resolvedStatus),
        ),
      );
    }

    items.sort((a, b) => a.dueDay.compareTo(b.dueDay));
    return items;
  }

  double get totalDebt =>
      activeDebtItems.fold(0, (sum, item) => sum + item.amount);

  double get paidAmount => activeDebtItems
      .where((item) => item.status == PaymentStatus.paid)
      .fold(0, (sum, item) => sum + item.amount);

  double get unpaidAmount => activeDebtItems
      .where((item) => item.status == PaymentStatus.unpaid)
      .fold(0, (sum, item) => sum + item.amount);

  double get pendingAmount => totalDebt - paidAmount;

  double get overdueAmount => activeDebtItems
      .where((item) => item.status == PaymentStatus.overdue)
      .fold(0, (sum, item) => sum + item.amount);

  double get monthlyPayable => totalDebt;

  int get activeDebtCount => debts.where((debt) => debt.active).length;

  double get paymentProgressPercent =>
      totalDebt == 0 ? 0 : (paidAmount / totalDebt) * 100;

  double get remainingIncome => (currentIncome?.amount ?? 0) - totalDebt;

  bool get isMoneyEnough => remainingIncome >= 0;

  String get insightText =>
      isMoneyEnough ? 'เดือนนี้เงินเหลือ' : 'เดือนนี้เงินไม่พอ';

  List<DebtWithPayment> get upcomingDebts {
    return activeDebtItems
        .where((item) => item.status != PaymentStatus.paid)
        .take(5)
        .toList();
  }

  List<DebtWithPayment> filterDebts({
    required DebtFilter filter,
    String query = '',
  }) {
    Iterable<DebtWithPayment> items = activeDebtItems;

    items = switch (filter) {
      DebtFilter.all => items,
      DebtFilter.unpaid => items.where(
        (item) =>
            item.status == PaymentStatus.unpaid ||
            item.status == PaymentStatus.upcoming,
      ),
      DebtFilter.paid => items.where(
        (item) => item.status == PaymentStatus.paid,
      ),
      DebtFilter.overdue => items.where(
        (item) => item.status == PaymentStatus.overdue,
      ),
    };

    if (query.trim().isNotEmpty) {
      final keyword = query.trim().toLowerCase();
      items = items.where(
        (item) =>
            item.name.toLowerCase().contains(keyword) ||
            item.category.toLowerCase().contains(keyword),
      );
    }

    return items.toList();
  }

  List<DebtWithPayment> debtsForCalendarDay(DateTime day) {
    if (day.month != DateTime.now().month || day.year != DateTime.now().year) {
      return [];
    }

    return activeDebtItems
        .where((item) => item.debt.dueDay == day.day)
        .toList();
  }

  Map<int, Set<PaymentStatus>> get calendarStatusByDay {
    final map = <int, Set<PaymentStatus>>{};
    for (final item in activeDebtItems) {
      map.putIfAbsent(item.dueDay, () => {}).add(item.status);
    }
    return map;
  }

  Map<String, double> get categoryTotals {
    final totals = <String, double>{};
    for (final item in activeDebtItems) {
      totals.update(
        item.category,
        (value) => value + item.amount,
        ifAbsent: () => item.amount,
      );
    }
    return totals;
  }

  List<DebtWithPayment> get topDebts {
    final sorted = [...activeDebtItems]
      ..sort((a, b) => b.amount.compareTo(a.amount));
    return sorted.take(5).toList();
  }

  double expenseTotalForMonth(String monthKey) {
    final stored = allPayments
        .where((payment) => payment.month == monthKey)
        .toList();
    if (stored.isNotEmpty) {
      return stored.fold<double>(0, (sum, payment) => sum + payment.amount);
    }

    if (monthKey == selectedMonth) {
      return totalDebt;
    }

    return debts
        .where((debt) => debt.active)
        .fold<double>(0, (sum, debt) => sum + debt.defaultAmount);
  }

  List<MonthTrendPoint> get lastSixMonthTrendPoints {
    return MonthUtils.lastNMonths(6).map((monthDate) {
      final monthKey = MonthUtils.monthKeyFromDate(monthDate);
      return MonthTrendPoint(
        monthKey: monthKey,
        label: MonthUtils.thaiMonthShort(monthDate),
        amount: expenseTotalForMonth(monthKey),
      );
    }).toList();
  }

  DebtWithPayment? findDebtItem(String debtId) {
    try {
      return activeDebtItems.firstWhere((item) => item.id == debtId);
    } on StateError {
      return null;
    }
  }

  Future<void> setMonthlyIncome(double amount) async {
    final income = Income(
      id: currentIncome?.id ?? _uuid.v4(),
      month: selectedMonth,
      amount: amount,
      note: currentIncome?.note,
      createdAt: currentIncome?.createdAt ?? DateTime.now(),
    );

    currentIncome = await _repository.saveIncome(income);
    notifyListeners();
  }

  Future<void> markAsPaid(String debtId) async {
    final item = findDebtItem(debtId);
    if (item == null) {
      return;
    }

    final updated = item.payment.copyWith(
      status: PaymentStatus.paid,
      paidAmount: item.amount,
      paidDate: DateTime.now(),
      paymentMethod: 'เงินสด/โอน',
      updatedAt: DateTime.now(),
    );

    await _repository.savePayment(updated);
    await refresh();
  }

  Future<void> uploadToGoogleSheets(GoogleSheetsService sheetsService) async {
    await sheetsService.pushDebts(debts);
    await sheetsService.pushPayments(allPayments);
    final income = currentIncome;
    if (income != null) {
      await sheetsService.pushIncome(income);
    }
  }

  Future<void> downloadFromGoogleSheets(
    GoogleSheetsService sheetsService,
  ) async {
    final syncedDebts = await sheetsService.pullDebts();
    final syncedPayments = await sheetsService.pullPayments();
    final syncedIncome = await sheetsService.pullIncome(selectedMonth);

    for (final debt in syncedDebts) {
      await _repository.saveDebt(debt);
    }

    for (final payment in syncedPayments) {
      await _repository.savePayment(payment);
    }

    if (syncedIncome != null) {
      await _repository.saveIncome(syncedIncome);
    }

    await refresh();
  }

  Future<void> saveDebt({
    String? id,
    required String name,
    required DebtType type,
    required int dueDay,
    required DueRule dueRule,
    required double defaultAmount,
    String? note,
    bool active = true,
  }) async {
    final repo = _repository;
    final debtId =
        id ?? (repo is LocalFinanceRepository ? repo.generateId() : _uuid.v4());
    final existing = id != null ? await _repository.getDebtById(id) : null;

    final debt = Debt(
      id: debtId,
      name: name,
      type: type,
      dueDay: dueDay,
      dueRule: dueRule,
      defaultAmount: defaultAmount,
      note: note,
      color: existing?.color ?? 0xFF2F6BFF,
      active: active,
      createdAt: existing?.createdAt ?? DateTime.now(),
    );

    await _repository.saveDebt(debt);

    if (existing == null) {
      final payment = Payment(
        id: '$debtId-$selectedMonth',
        debtId: debtId,
        month: selectedMonth,
        amount: defaultAmount,
        status: PaymentStatus.unpaid,
        updatedAt: DateTime.now(),
      );
      await _repository.savePayment(payment);
    } else {
      final payment = payments.firstWhere((p) => p.debtId == debtId);
      await _repository.savePayment(
        payment.copyWith(amount: defaultAmount, updatedAt: DateTime.now()),
      );
    }

    await refresh();
  }
}
