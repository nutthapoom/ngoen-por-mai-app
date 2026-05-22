import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/main_summary_card.dart';
import 'widgets/quick_stats_row.dart';
import 'widgets/upcoming_debt_list.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  static const _quickStats = [
    QuickStatData(
      label: 'รายรับ',
      value: '45,000',
      helperText: 'บาท',
      icon: Icons.trending_up_rounded,
      color: AppColors.success,
    ),
    QuickStatData(
      label: 'รายจ่าย',
      value: '28,450',
      helperText: 'บาท',
      icon: Icons.trending_down_rounded,
      color: AppColors.warning,
    ),
    QuickStatData(
      label: 'คงเหลือ',
      value: '16,550',
      helperText: 'บาท',
      icon: Icons.account_balance_wallet_rounded,
      color: AppColors.primary,
    ),
  ];

  static const _upcomingDebts = [
    DebtItemData(
      title: 'บัตรเครดิต',
      dueText: 'ครบกำหนด 25 ม.ค.',
      amount: '4,200 บาท',
      statusText: 'อีก 5 วัน',
    ),
    DebtItemData(
      title: 'ผ่อนโทรศัพท์',
      dueText: 'ครบกำหนด 28 ม.ค.',
      amount: '1,890 บาท',
      statusText: 'อีก 8 วัน',
    ),
    DebtItemData(
      title: 'สินเชื่อส่วนบุคคล',
      dueText: 'ครบกำหนด 2 ก.พ.',
      amount: '6,500 บาท',
      statusText: 'อีก 13 วัน',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 32, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DashboardHeader(
              title: 'เงินพอมั้ย',
              subtitle: 'สรุปภาพรวมเดือนนี้',
            ),
            SizedBox(height: 24),
            MainSummaryCard(
              balance: '16,550 บาท',
              income: '45,000 บาท',
              expense: '28,450 บาท',
            ),
            SizedBox(height: 20),
            QuickStatsRow(stats: _quickStats),
            SizedBox(height: 28),
            UpcomingDebtList(debts: _upcomingDebts),
            SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
