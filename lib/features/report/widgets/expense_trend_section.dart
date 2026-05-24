import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/models/month_trend_point.dart';
import '../../../shared/widgets/app_card.dart';
import 'expense_trend_chart.dart';

class ExpenseTrendSection extends StatefulWidget {
  const ExpenseTrendSection({required this.points, super.key});

  final List<MonthTrendPoint> points;

  @override
  State<ExpenseTrendSection> createState() => _ExpenseTrendSectionState();
}

class _ExpenseTrendSectionState extends State<ExpenseTrendSection> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'แนวโน้มรายจ่าย 6 เดือน',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            IconButton(
              onPressed: () => setState(() => _expanded = !_expanded),
              icon: Icon(
                _expanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                color: AppColors.textSecondary,
              ),
              tooltip: _expanded ? 'ย่อ' : 'ขยาย',
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              constraints: const BoxConstraints(
                minWidth: 40,
                minHeight: 40,
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: _expanded
              ? Column(
                  children: [
                    const SizedBox(height: 12),
                    AppCard(
                      child: SizedBox(
                        height: 240,
                        child: ExpenseTrendChart(points: widget.points),
                      ),
                    ),
                  ],
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
