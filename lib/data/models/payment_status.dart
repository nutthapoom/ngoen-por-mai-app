import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum PaymentStatus {
  unpaid('ยังไม่จ่าย'),
  paid('จ่ายแล้ว'),
  overdue('เลยกำหนด'),
  upcoming('ใกล้ถึงกำหนด');

  const PaymentStatus(this.label);

  final String label;

  Color get color {
    return switch (this) {
      PaymentStatus.unpaid => AppColors.warning,
      PaymentStatus.paid => AppColors.success,
      PaymentStatus.overdue => AppColors.danger,
      PaymentStatus.upcoming => AppColors.primary,
    };
  }
}
