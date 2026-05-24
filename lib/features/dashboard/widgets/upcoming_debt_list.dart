import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/month_utils.dart';
import '../../../data/models/debt_with_payment.dart';
import '../../../data/models/debt_type.dart';

class UpcomingDebtList extends StatelessWidget {
  const UpcomingDebtList({
    required this.debts,
    required this.selectedMonth,
    this.onDebtTap,
    super.key,
  });

  final List<DebtWithPayment> debts;
  final String selectedMonth;
  final ValueChanged<String>? onDebtTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'รายการที่ใกล้ถึงกำหนด',
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => context.go('/debts'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'ดูทั้งหมด',
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (debts.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
              child: Text(
                'ไม่มีรายการใกล้ถึงกำหนด',
                style: textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else
            Column(
              children: [
                for (final debt in debts) ...[
                  _DebtRow(
                    debt: debt,
                    selectedMonth: selectedMonth,
                    onTap: onDebtTap == null ? null : () => onDebtTap!(debt.id),
                  ),
                  if (debt != debts.last)
                    Divider(
                      height: 1,
                      thickness: 1,
                      color: AppColors.border.withValues(alpha: 0.7),
                      indent: 14,
                      endIndent: 14,
                    ),
                ],
                const SizedBox(height: 2),
              ],
            ),
        ],
      ),
    );
  }
}

class _DebtRow extends StatelessWidget {
  const _DebtRow({required this.debt, required this.selectedMonth, this.onTap});

  final DebtWithPayment debt;
  final String selectedMonth;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final dueDate = _effectiveDueDate(debt, selectedMonth);
    final daysUntilDue = _daysUntilDue(dueDate);
    final dueColor = _dueColor(daysUntilDue);
    final dueLabel = _dueDateLabel(dueDate);
    final dueDetailLabel = _dueDetailLabel(daysUntilDue);
    final amountText = CurrencyFormatter.format(debt.amount, suffix: '');

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            children: [
              SizedBox(
                width: 46,
                child: Text(
                  dueLabel,
                  style: textTheme.labelLarge?.copyWith(
                    color: dueColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      debt.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Row(
                      children: [
                        if (daysUntilDue == 0) ...[
                          Icon(
                            Icons.warning_amber_rounded,
                            size: 12,
                            color: dueColor,
                          ),
                          const SizedBox(width: 3),
                        ],
                        Expanded(
                          child: Text(
                            dueDetailLabel,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: dueColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amountText,
                    style: textTheme.bodyMedium?.copyWith(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'บาท',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textSecondary.withValues(alpha: 0.6),
              ),
            ],
          ),
        ),
      ),
    );
  }

  DateTime _effectiveDueDate(DebtWithPayment debt, String monthKey) {
    final monthDate = MonthUtils.dateFromMonthKey(monthKey);
    final lastDay = DateTime(monthDate.year, monthDate.month + 1, 0).day;
    final day = debt.dueDay.clamp(1, lastDay);
    final dueDate = DateTime(monthDate.year, monthDate.month, day);

    return switch (debt.debt.dueRule) {
      DueRule.onDay => dueDate,
      DueRule.beforeDay => dueDate.subtract(const Duration(days: 1)),
    };
  }

  String _dueDateLabel(DateTime dueDate) {
    final day = dueDate.day.toString().padLeft(2, '0');
    final monthShort = MonthUtils.thaiMonthShort(dueDate);
    return '$day $monthShort';
  }

  int _daysUntilDue(DateTime dueDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDateOnly = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return dueDateOnly.difference(today).inDays;
  }

  Color _dueColor(int daysUntilDue) {
    if (daysUntilDue < 0) {
      return AppColors.danger;
    }

    if (daysUntilDue == 0) {
      return AppColors.warning;
    }

    return AppColors.success;
  }

  String _dueDetailLabel(int daysUntilDue) {
    if (daysUntilDue < 0) {
      return 'เกินกำหนดชำระมาแล้ว ${daysUntilDue.abs()} วัน';
    }

    if (daysUntilDue == 0) {
      return 'ครบกำหนดชำระวันนี้';
    }

    return 'จะถึงกำหนดชำระในอีก $daysUntilDue วัน';
  }
}
