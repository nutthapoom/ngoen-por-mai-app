import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/month_utils.dart';
import '../../shared/widgets/loading_overlay.dart';
import 'widgets/main_summary_card.dart';
import 'widgets/quick_stats_row.dart';
import 'widgets/upcoming_debt_list.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final _scrollController = ScrollController();
  final _monthScrollController = ScrollController();
  late final List<DateTime> _monthChips;
  late final String _currentMonthKey;
  bool _didAutoScrollToCurrentMonth = false;

  static const _monthChipWidth = 74.0;
  static const _monthChipGap = 10.0;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    _currentMonthKey = MonthUtils.monthKeyFromDate(currentMonth);
    _monthChips = List.generate(
      21,
      (index) => DateTime(currentMonth.year, currentMonth.month - 10 + index),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _monthScrollController.dispose();
    super.dispose();
  }

  void _scrollMonthToKey(String monthKey) {
    if (!_monthScrollController.hasClients) {
      return;
    }

    final index = _monthChips.indexWhere(
      (month) => MonthUtils.monthKeyFromDate(month) == monthKey,
    );
    if (index < 0) {
      return;
    }

    final viewportWidth = _monthScrollController.position.viewportDimension;
    final itemExtent = _monthChipWidth + _monthChipGap;
    final targetOffset =
        (index * itemExtent) - (viewportWidth - _monthChipWidth) / 2;
    final clampedOffset = targetOffset
        .clamp(
          _monthScrollController.position.minScrollExtent,
          _monthScrollController.position.maxScrollExtent,
        )
        .toDouble();

    _monthScrollController.animateTo(
      clampedOffset,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _selectMonth(AppProvider provider, String monthKey) async {
    _scrollMonthToKey(monthKey);
    await provider.setSelectedMonth(monthKey);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: LoadingOverlay(),
          );
        }

        final topPadding = MediaQuery.of(context).padding.top;
        if (!_didAutoScrollToCurrentMonth) {
          _didAutoScrollToCurrentMonth = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollMonthToKey(_currentMonthKey);
          });
        }

        return Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(height: 260, color: Colors.white),
              ),
              RefreshIndicator(
                color: Colors.white,
                backgroundColor: AppColors.primary,
                onRefresh: provider.refresh,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: topPadding + 152,
                      left: 16,
                      right: 16,
                      bottom: 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MainSummaryCard(
                          totalAmount: provider.totalDebt.round(),
                          paidPercent: provider.paymentProgressPercent.round(),
                          itemCount: provider.activeDebtCount,
                          categoryTotals: provider.categoryTotals,
                          isMoneyEnough: provider.isMoneyEnough,
                        ),
                        const SizedBox(height: 14),
                        QuickStatsRow(
                          stats: [
                            QuickStatData(
                              title: 'ต้องจ่ายเดือนนี้',
                              amount: provider.monthlyPayable.round(),
                              icon: Icons.account_balance_wallet_outlined,
                              color: AppColors.primary,
                            ),
                            QuickStatData(
                              title: 'จ่ายแล้ว',
                              amount: provider.paidAmount.round(),
                              icon: Icons.check_circle_outline_rounded,
                              color: AppColors.success,
                            ),
                            QuickStatData(
                              title: 'ค้างจ่าย',
                              amount: provider.pendingAmount.round(),
                              icon: Icons.schedule_rounded,
                              color: AppColors.warning,
                            ),
                            QuickStatData(
                              title: 'เงินเดือนเหลือ',
                              amount: provider.remainingIncome.round(),
                              icon: Icons.savings_outlined,
                              color: provider.remainingIncome < 0
                                  ? AppColors.danger
                                  : const Color(0xFF8B5CF6),
                              showSign: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        UpcomingDebtList(
                          debts: provider.upcomingDebts,
                          selectedMonth: provider.selectedMonth,
                          onDebtTap: (id) => context.push('/debt/$id'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _PinnedDashboardHeader(
                monthScrollController: _monthScrollController,
                topPadding: topPadding,
                months: _monthChips,
                selectedMonthKey: provider.selectedMonth,
                onMonthTap: (monthKey) => _selectMonth(provider, monthKey),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PinnedDashboardHeader extends StatelessWidget {
  const _PinnedDashboardHeader({
    required this.monthScrollController,
    required this.topPadding,
    required this.months,
    required this.selectedMonthKey,
    required this.onMonthTap,
  });

  final ScrollController monthScrollController;
  final double topPadding;
  final List<DateTime> months;
  final String selectedMonthKey;
  final ValueChanged<String> onMonthTap;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(16, topPadding + 20, 16, 12),
        color: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            IgnorePointer(
              child: Text(
                'สรุปภาพรวม',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 12),
            _MonthChipScroller(
              controller: monthScrollController,
              months: months,
              selectedMonthKey: selectedMonthKey,
              onMonthTap: onMonthTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthChipScroller extends StatelessWidget {
  const _MonthChipScroller({
    required this.controller,
    required this.months,
    required this.selectedMonthKey,
    required this.onMonthTap,
  });

  final ScrollController controller;
  final List<DateTime> months;
  final String selectedMonthKey;
  final ValueChanged<String> onMonthTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 76,
      child: ListView.separated(
        controller: controller,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        itemCount: months.length,
        separatorBuilder: (context, index) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final month = months[index];
          final monthKey = MonthUtils.monthKeyFromDate(month);
          final isSelected = monthKey == selectedMonthKey;

          return SizedBox(
            width: _DashboardPageState._monthChipWidth,
            child: Column(
              children: [
                _MonthChip(
                  month: month,
                  isSelected: isSelected,
                  onTap: () => onMonthTap(monthKey),
                ),
                const SizedBox(height: 6),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: isSelected ? 10 : 0,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MonthChip extends StatelessWidget {
  const _MonthChip({
    required this.month,
    required this.isSelected,
    required this.onTap,
  });

  final DateTime month;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = isSelected ? Colors.white : AppColors.textPrimary;
    final borderColor = isSelected
        ? AppColors.primary
        : AppColors.border.withValues(alpha: 0.85);

    return Material(
      color: isSelected ? AppColors.primary : Colors.white,
      borderRadius: BorderRadius.circular(16),
      elevation: isSelected ? 4 : 1,
      shadowColor: isSelected
          ? AppColors.primary.withValues(alpha: 0.28)
          : Colors.black.withValues(alpha: 0.08),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 58,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                MonthUtils.thaiMonthShort(month),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${month.year}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: textColor.withValues(alpha: isSelected ? 0.92 : 0.8),
                  fontWeight: FontWeight.w700,
                  height: 1.05,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
