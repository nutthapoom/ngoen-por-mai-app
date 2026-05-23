import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/month_utils.dart';
import '../../shared/widgets/loading_overlay.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/main_summary_card.dart';
import 'widgets/quick_stats_row.dart';
import 'widgets/upcoming_debt_list.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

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
                child: Container(
                  height: 260,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFF2F6BFF), Color(0xFF1746C8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                ),
              ),
              RefreshIndicator(
                color: Colors.white,
                backgroundColor: AppColors.primary,
                onRefresh: provider.refresh,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    padding: EdgeInsets.only(
                      top: topPadding + 20,
                      left: 16,
                      right: 16,
                      bottom: 24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DashboardHeader(
                          title: 'เงินพอมั้ย',
                          subtitle: MonthUtils.thaiMonthYear(),
                          lightText: true,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'รู้ก่อนจ่าย ไม่พลาดหนี้',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                        const SizedBox(height: 20),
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
            ],
          ),
        );
      },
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
                  'รายได้คงเหลือ ${CurrencyFormatter.format(remaining)}',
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
