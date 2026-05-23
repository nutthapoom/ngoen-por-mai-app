import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum PaymentStatus { unpaid, paid, overdue, upcoming }

class DebtPayment {
  const DebtPayment({
    required this.id,
    required this.name,
    required this.amount,
    required this.dueDay,
    required this.status,
    required this.category,
    this.note,
  });

  final String id;
  final String name;
  final double amount;
  final int dueDay;
  final PaymentStatus status;
  final String category;
  final String? note;

  String get formattedAmount {
    final amountText = amount % 1 == 0
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);

    return '$amountText บาท';
  }

  String get dueDateText => 'ครบกำหนดวันที่ $dueDay';

  String get statusText {
    return switch (status) {
      PaymentStatus.unpaid => 'ยังไม่จ่าย',
      PaymentStatus.paid => 'จ่ายแล้ว',
      PaymentStatus.overdue => 'เลยกำหนด',
      PaymentStatus.upcoming => 'ใกล้ถึงกำหนด',
    };
  }

  Color get statusColor {
    return switch (status) {
      PaymentStatus.unpaid => AppColors.warning,
      PaymentStatus.paid => AppColors.success,
      PaymentStatus.overdue => AppColors.danger,
      PaymentStatus.upcoming => AppColors.primary,
    };
  }
}
