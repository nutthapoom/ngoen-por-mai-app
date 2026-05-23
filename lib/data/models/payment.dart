import 'payment_status.dart';

class Payment {
  const Payment({
    required this.id,
    required this.debtId,
    required this.month,
    required this.amount,
    this.paidAmount = 0,
    required this.status,
    this.paidDate,
    this.paymentMethod,
    this.note,
    required this.updatedAt,
  });

  final String id;
  final String debtId;
  final String month;
  final double amount;
  final double paidAmount;
  final PaymentStatus status;
  final DateTime? paidDate;
  final String? paymentMethod;
  final String? note;
  final DateTime updatedAt;

  Payment copyWith({
    String? id,
    String? debtId,
    String? month,
    double? amount,
    double? paidAmount,
    PaymentStatus? status,
    DateTime? paidDate,
    String? paymentMethod,
    String? note,
    DateTime? updatedAt,
  }) {
    return Payment(
      id: id ?? this.id,
      debtId: debtId ?? this.debtId,
      month: month ?? this.month,
      amount: amount ?? this.amount,
      paidAmount: paidAmount ?? this.paidAmount,
      status: status ?? this.status,
      paidDate: paidDate ?? this.paidDate,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      note: note ?? this.note,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'debtId': debtId,
    'month': month,
    'amount': amount,
    'paidAmount': paidAmount,
    'status': status.name,
    'paidDate': paidDate?.toIso8601String(),
    'paymentMethod': paymentMethod,
    'note': note,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as String,
      debtId: json['debtId'] as String,
      month: json['month'] as String,
      amount: (json['amount'] as num).toDouble(),
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
      status: PaymentStatus.values.byName(json['status'] as String),
      paidDate: json['paidDate'] != null
          ? DateTime.parse(json['paidDate'] as String)
          : null,
      paymentMethod: json['paymentMethod'] as String?,
      note: json['note'] as String?,
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
