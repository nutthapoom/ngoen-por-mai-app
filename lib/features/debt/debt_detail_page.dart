import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/currency_formatter.dart';
import '../../core/utils/month_utils.dart';
import '../../data/models/payment_status.dart';
import '../../domain/repositories/finance_repository.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../../shared/widgets/status_badge.dart';

class DebtDetailPage extends StatefulWidget {
  const DebtDetailPage({required this.debtId, super.key});

  final String debtId;

  @override
  State<DebtDetailPage> createState() => _DebtDetailPageState();
}

class _DebtDetailPageState extends State<DebtDetailPage> {
  bool _loadingHistory = true;
  List<_HistoryItem> _history = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final repository = context.read<FinanceRepository>();
    final payments = await repository.getPaymentsForDebt(widget.debtId);
    if (!mounted) {
      return;
    }

    setState(() {
      _history = payments
          .map(
            (payment) => _HistoryItem(
              month: MonthUtils.thaiMonthLabel(payment.month),
              amount: payment.amount,
              status: payment.status,
              paidDate: payment.paidDate,
            ),
          )
          .toList();
      _loadingHistory = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        final item = provider.findDebtItem(widget.debtId);

        if (provider.isLoading || item == null) {
          return const Scaffold(body: LoadingOverlay());
        }

        final isPaid = item.status == PaymentStatus.paid;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('รายละเอียดหนี้'),
            actions: [
              IconButton(
                onPressed: () => context.push('/debt/${widget.debtId}/edit'),
                icon: const Icon(Icons.edit_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.name,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ),
                        StatusBadge(
                          label: item.status.label,
                          color: item.status.color,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _InfoRow(label: 'หมวดหมู่', value: item.category),
                    _InfoRow(label: 'กำหนดชำระ', value: item.dueDateText),
                    _InfoRow(
                      label: 'ยอดชำระเดือนนี้',
                      value: CurrencyFormatter.format(item.amount),
                    ),
                    if (item.debt.note?.isNotEmpty == true)
                      _InfoRow(label: 'หมายเหตุ', value: item.debt.note!),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'ประวัติการชำระ',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              if (_loadingHistory)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_history.isEmpty)
                Text(
                  'ยังไม่มีประวัติ',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                )
              else
                ..._history.map(
                  (history) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AppCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  history.month,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(fontWeight: FontWeight.w700),
                                ),
                                if (history.paidDate != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'จ่ายเมื่อ ${history.paidDate!.day}/${history.paidDate!.month}/${history.paidDate!.year}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              StatusBadge(
                                label: history.status.label,
                                color: history.status.color,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                CurrencyFormatter.format(history.amount),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: isPaid
                    ? null
                    : () async {
                        await provider.markAsPaid(widget.debtId);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('บันทึกการชำระแล้ว')),
                          );
                        }
                      },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.success,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(
                  isPaid ? 'ชำระแล้ว' : 'ทำเครื่องหมายว่าจ่ายแล้ว',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryItem {
  const _HistoryItem({
    required this.month,
    required this.amount,
    required this.status,
    this.paidDate,
  });

  final String month;
  final double amount;
  final PaymentStatus status;
  final DateTime? paidDate;
}
