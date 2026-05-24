import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/currency_formatter.dart';

class QuickStatData {
  const QuickStatData({
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    this.showSign = false,
  });

  final String title;
  final int amount;
  final IconData icon;
  final Color color;
  final bool showSign;
}

class QuickStatsRow extends StatelessWidget {
  const QuickStatsRow({required this.stats, super.key});

  final List<QuickStatData> stats;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 118,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final stat in stats) ...[
            Expanded(child: _QuickStatCard(stat: stat)),
            if (stat != stats.last) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}

class _QuickStatCard extends StatelessWidget {
  const _QuickStatCard({required this.stat});

  final QuickStatData stat;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final amountText = CurrencyFormatter.format(
      stat.amount,
      showSign: stat.showSign,
      suffix: '',
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: stat.color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(stat.icon, size: 15, color: stat.color),
          ),
          const SizedBox(height: 7),
          SizedBox(
            height: 24,
            child: Text(
              stat.title,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(
                color: AppColors.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 10,
                height: 1.12,
              ),
            ),
          ),
          const Spacer(),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              amountText,
              style: textTheme.labelMedium?.copyWith(
                color: stat.color,
                fontWeight: FontWeight.w800,
                fontSize: 11,
                height: 1,
              ),
            ),
          ),
          Text(
            'บาท',
            style: textTheme.labelSmall?.copyWith(
              color: stat.color,
              fontWeight: FontWeight.w600,
              fontSize: 9,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}
