import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../data/mock/mock_dashboard_data.dart';
import 'dashboard_view_model.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/main_summary_card.dart';
import 'widgets/quick_stats_row.dart';
import 'widgets/upcoming_debt_list.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const _viewModel = DashboardViewModel(
    income: MockDashboardData.income,
    debtPayments: MockDashboardData.debtPayments,
  );

  @override
  Widget build(BuildContext context) {
    final viewModel = _viewModel;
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
          SingleChildScrollView(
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
                  const DashboardHeader(
                    title: 'เงินพอมั้ย',
                    subtitle: 'สรุปภาพรวมเดือนนี้',
                  ),
                  const SizedBox(height: 20),
                  MainSummaryCard(
                    income: viewModel.income,
                    totalDebt: viewModel.totalDebt,
                    paidAmount: viewModel.paidAmount,
                    remainingAmount: viewModel.remainingAmount,
                  ),
                  const SizedBox(height: 16),
                  QuickStatsRow(
                    stats: [
                      QuickStatData(
                        title: 'ต้องจ่าย',
                        amount: viewModel.totalDebt,
                        icon: Icons.receipt_long_rounded,
                        color: AppColors.primary,
                      ),
                      QuickStatData(
                        title: 'จ่ายแล้ว',
                        amount: viewModel.paidAmount,
                        icon: Icons.check_circle_rounded,
                        color: AppColors.success,
                      ),
                      QuickStatData(
                        title: 'ยังไม่จ่าย',
                        amount: viewModel.outstandingAmount,
                        icon: Icons.error_rounded,
                        color: AppColors.danger,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  UpcomingDebtList(debts: viewModel.upcomingPayments),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
