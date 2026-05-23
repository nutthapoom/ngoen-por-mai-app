import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../app/providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/debt_type.dart';

class DebtFormPage extends StatefulWidget {
  const DebtFormPage({this.debtId, super.key});

  final String? debtId;

  @override
  State<DebtFormPage> createState() => _DebtFormPageState();
}

class _DebtFormPageState extends State<DebtFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _dueDayController = TextEditingController();
  final _noteController = TextEditingController();

  DebtType _type = DebtType.other;
  DueRule _dueRule = DueRule.onDay;
  bool _active = true;
  bool _saving = false;

  bool get isEditing => widget.debtId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadDebt());
    }
  }

  void _loadDebt() {
    final item = context.read<AppProvider>().findDebtItem(widget.debtId!);
    if (item == null) {
      return;
    }

    _nameController.text = item.name;
    _amountController.text = item.amount.toStringAsFixed(0);
    _dueDayController.text = item.dueDay.toString();
    _noteController.text = item.debt.note ?? '';
    setState(() {
      _type = item.debt.type;
      _dueRule = item.debt.dueRule;
      _active = item.debt.active;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _dueDayController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);

    await context.read<AppProvider>().saveDebt(
      id: widget.debtId,
      name: _nameController.text.trim(),
      type: _type,
      dueDay: int.parse(_dueDayController.text.trim()),
      dueRule: _dueRule,
      defaultAmount: double.parse(_amountController.text.trim()),
      note: _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim(),
      active: _active,
    );

    if (mounted) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(isEditing ? 'แก้ไขหนี้' : 'เพิ่มหนี้'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'ชื่อหนี้',
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (value) =>
                  value == null || value.trim().isEmpty ? 'กรุณากรอกชื่อ' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<DebtType>(
              initialValue: _type,
              decoration: const InputDecoration(
                labelText: 'หมวดหมู่',
                filled: true,
                fillColor: Colors.white,
              ),
              items: DebtType.values
                  .map(
                    (type) => DropdownMenuItem(
                      value: type,
                      child: Text(type.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _type = value);
                }
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'ยอดชำระเริ่มต้น (บาท)',
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'กรุณากรอกยอด';
                }
                if (double.tryParse(value) == null) {
                  return 'ยอดไม่ถูกต้อง';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _dueDayController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              decoration: const InputDecoration(
                labelText: 'วันครบกำหนด (1-31)',
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (value) {
                final day = int.tryParse(value ?? '');
                if (day == null || day < 1 || day > 31) {
                  return 'วันไม่ถูกต้อง';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<DueRule>(
              initialValue: _dueRule,
              decoration: const InputDecoration(
                labelText: 'รูปแบบกำหนดชำระ',
                filled: true,
                fillColor: Colors.white,
              ),
              items: DueRule.values
                  .map(
                    (rule) => DropdownMenuItem(
                      value: rule,
                      child: Text(rule.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _dueRule = value);
                }
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'หมายเหตุ',
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              value: _active,
              onChanged: (value) => setState(() => _active = value),
              title: const Text('ใช้งาน'),
              subtitle: const Text('ปิดเพื่อซ่อนจากรายการหลัก'),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _submit,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      isEditing ? 'บันทึกการแก้ไข' : 'เพิ่มหนี้',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
