import 'package:flutter/material.dart';

import 'debt_type.dart';

class Debt {
  const Debt({
    required this.id,
    required this.name,
    required this.type,
    required this.dueDay,
    required this.dueRule,
    required this.defaultAmount,
    this.note,
    this.color = 0xFF2F6BFF,
    this.active = true,
    required this.createdAt,
  });

  final String id;
  final String name;
  final DebtType type;
  final int dueDay;
  final DueRule dueRule;
  final double defaultAmount;
  final String? note;
  final int color;
  final bool active;
  final DateTime createdAt;

  Color get displayColor => Color(color);

  String get dueDateLabel {
    return switch (dueRule) {
      DueRule.onDay => 'ครบกำหนดวันที่ $dueDay',
      DueRule.beforeDay => 'ชำระก่อนวันที่ $dueDay',
    };
  }

  Debt copyWith({
    String? id,
    String? name,
    DebtType? type,
    int? dueDay,
    DueRule? dueRule,
    double? defaultAmount,
    String? note,
    int? color,
    bool? active,
    DateTime? createdAt,
  }) {
    return Debt(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      dueDay: dueDay ?? this.dueDay,
      dueRule: dueRule ?? this.dueRule,
      defaultAmount: defaultAmount ?? this.defaultAmount,
      note: note ?? this.note,
      color: color ?? this.color,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    'dueDay': dueDay,
    'dueRule': dueRule.name,
    'defaultAmount': defaultAmount,
    'note': note,
    'color': color,
    'active': active,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Debt.fromJson(Map<String, dynamic> json) {
    return Debt(
      id: json['id'] as String,
      name: json['name'] as String,
      type: DebtType.values.byName(json['type'] as String),
      dueDay: json['dueDay'] as int,
      dueRule: DueRule.values.byName(json['dueRule'] as String),
      defaultAmount: (json['defaultAmount'] as num).toDouble(),
      note: json['note'] as String?,
      color: json['color'] as int? ?? 0xFF2F6BFF,
      active: json['active'] as bool? ?? true,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
