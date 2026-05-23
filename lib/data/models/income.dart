class Income {
  const Income({
    required this.id,
    required this.month,
    required this.amount,
    this.note,
    required this.createdAt,
  });

  final String id;
  final String month;
  final double amount;
  final String? note;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'month': month,
    'amount': amount,
    'note': note,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Income.fromJson(Map<String, dynamic> json) {
    return Income(
      id: json['id'] as String,
      month: json['month'] as String,
      amount: (json['amount'] as num).toDouble(),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
