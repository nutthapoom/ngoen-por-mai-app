import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/month_utils.dart';

const _monthsPerPage = 10;

Future<String?> showMonthPickerSheet(
  BuildContext context, {
  required String selectedMonthKey,
  DateTime? earliestMonth,
}) {
  final months = MonthUtils.selectableMonths(
    from: earliestMonth ?? DateTime(2020),
    to: DateTime.now(),
  );

  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return _MonthPickerSheet(
        months: months,
        selectedMonthKey: selectedMonthKey,
      );
    },
  );
}

class _MonthPickerSheet extends StatefulWidget {
  const _MonthPickerSheet({
    required this.months,
    required this.selectedMonthKey,
  });

  final List<DateTime> months;
  final String selectedMonthKey;

  @override
  State<_MonthPickerSheet> createState() => _MonthPickerSheetState();
}

class _MonthPickerSheetState extends State<_MonthPickerSheet> {
  late int _pageIndex;

  @override
  void initState() {
    super.initState();
    _pageIndex = MonthUtils.pageIndexForMonth(
      widget.months,
      widget.selectedMonthKey,
      _monthsPerPage,
    );
  }

  int get _pageCount =>
      MonthUtils.pageCount(widget.months.length, _monthsPerPage);

  List<DateTime> get _visibleMonths => MonthUtils.monthsOnPage(
        widget.months,
        _pageIndex,
        _monthsPerPage,
      );

  @override
  Widget build(BuildContext context) {
    final visibleMonths = _visibleMonths;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
            child: Row(
              children: [
                Text(
                  'เลือกเดือน',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                  color: AppColors.textSecondary,
                ),
              ],
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 0),
            itemCount: visibleMonths.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final month = visibleMonths[index];
              final monthKey = MonthUtils.monthKeyFromDate(month);
              final isSelected = monthKey == widget.selectedMonthKey;

              return ListTile(
                onTap: () => Navigator.pop(context, monthKey),
                title: Text(
                  MonthUtils.thaiMonthYearCe(month),
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.textPrimary,
                  ),
                ),
                trailing: isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        color: AppColors.primary,
                      )
                    : null,
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: _pageIndex > 0
                      ? () => setState(() => _pageIndex -= 1)
                      : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                  label: const Text('10 เดือนก่อน'),
                ),
                const Spacer(),
                Text(
                  '${_pageIndex + 1}/$_pageCount',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: _pageIndex < _pageCount - 1
                      ? () => setState(() => _pageIndex += 1)
                      : null,
                  icon: const Icon(Icons.chevron_right_rounded),
                  label: const Text('10 เดือนหลัง'),
                  iconAlignment: IconAlignment.end,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
