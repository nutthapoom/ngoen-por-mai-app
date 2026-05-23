import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/month_utils.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../../shared/widgets/month_picker_sheet.dart';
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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _pickMonth(BuildContext context, AppProvider provider) async {
    final picked = await showMonthPickerSheet(
      context,
      selectedMonthKey: provider.selectedMonth,
    );

    if (picked == null || !context.mounted) {
      return;
    }

    await provider.setSelectedMonth(picked);
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: LoadingOverlay(),
          );
        }

        final topPadding = MediaQuery.of(context).padding.top;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: AnimatedBuilder(
                  animation: _scrollController,
                  builder: (context, _) {
                    final offset = _scrollController.hasClients
                        ? _scrollController.offset
                        : 0.0;
                    final scrollProgress = (offset / 72.0).clamp(0.0, 1.0);

                    return Container(
                      height: 260,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Color.lerp(
                              const Color(0xFF2F6BFF),
                              Colors.white,
                              scrollProgress,
                            )!,
                            Color.lerp(
                              const Color(0xFF1746C8),
                              Colors.white,
                              scrollProgress,
                            )!,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: const BorderRadius.only(
                          bottomLeft: Radius.circular(24),
                          bottomRight: Radius.circular(24),
                        ),
                      ),
                    );
                  },
                ),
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
                      top: topPadding + 126,
                      left: 16,
                      right: 16,
                      bottom: 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MainSummaryCard(
                          income: provider.currentIncome?.amount.round() ?? 0,
                          totalDebt: provider.totalDebt.round(),
                          paidAmount: provider.paidAmount.round(),
                          remainingAmount: provider.remainingIncome.round(),
                        ),
                        const SizedBox(height: 16),
                        QuickStatsRow(
                          stats: [
                            QuickStatData(
                              title: 'ต้องจ่ายเดือนนี้',
                              amount: provider.monthlyPayable.round(),
                              icon: Icons.receipt_long_rounded,
                              color: AppColors.primary,
                            ),
                            QuickStatData(
                              title: 'จ่ายแล้ว',
                              amount: provider.paidAmount.round(),
                              icon: Icons.check_circle_rounded,
                              color: AppColors.success,
                            ),
                            QuickStatData(
                              title: 'เลยกำหนด',
                              amount: provider.overdueAmount.round(),
                              icon: Icons.warning_rounded,
                              color: AppColors.danger,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _IncomeBanner(
                          remaining: provider.remainingIncome,
                          insight: provider.insightText,
                          isEnough: provider.isMoneyEnough,
                        ),
                        const SizedBox(height: 20),
                        UpcomingDebtList(
                          debts: provider.upcomingDebts,
                          onDebtTap: (id) => context.push('/debt/$id'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _PinnedDashboardHeader(
                controller: _scrollController,
                topPadding: topPadding,
                monthLabel: MonthUtils.thaiMonthYearCeLabel(provider.selectedMonth),
                onMonthTap: () => _pickMonth(context, provider),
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
    required this.controller,
    required this.topPadding,
    required this.monthLabel,
    required this.onMonthTap,
  });

  final ScrollController controller;
  final double topPadding;
  final String monthLabel;
  final VoidCallback onMonthTap;

  static const _fadeDistance = 72.0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final offset = controller.hasClients ? controller.offset : 0.0;
        final scrollProgress = (offset / _fadeDistance).clamp(0.0, 1.0);
        final detailOpacity = 1.0 - scrollProgress;

        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: EdgeInsets.fromLTRB(16, topPadding + 20, 16, 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  const Color(0xFF2F6BFF).withValues(alpha: scrollProgress),
                  const Color(0xFF1746C8).withValues(alpha: scrollProgress),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                IgnorePointer(
                  child: Text(
                    'เงินพอมั้ย',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: IgnorePointer(
                        child: Opacity(
                          opacity: detailOpacity,
                          child: Text(
                            'รู้ก่อนจ่าย ไม่พลาดหนี้',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _MonthSelectorButton(
                      label: monthLabel,
                      onTap: onMonthTap,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MonthSelectorButton extends StatelessWidget {
  const _MonthSelectorButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Colors.white.withValues(alpha: 0.9),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IncomeBanner extends StatelessWidget {
  const _IncomeBanner({
    required this.remaining,
    required this.insight,
    required this.isEnough,
  });

  final double remaining;
  final String insight;
  final bool isEnough;

  @override
  Widget build(BuildContext context) {
    final color = isEnough ? AppColors.success : AppColors.danger;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Icon(
            isEnough
                ? Icons.sentiment_satisfied_alt_rounded
                : Icons.warning_amber_rounded,
            color: color,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insight,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'รายได้คงเหลือ ${CurrencyFormatter.format(remaining, showSign: true)}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
