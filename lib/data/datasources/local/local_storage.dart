import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  LocalStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _debtsKey = 'debts_v1';
  static const _paymentsKey = 'payments_v1';
  static const _incomeKey = 'income_v1';

  List<Map<String, dynamic>>? readDebts() {
    return _readList(_debtsKey);
  }

  Future<void> writeDebts(List<Map<String, dynamic>> data) async {
    await _prefs.setString(_debtsKey, jsonEncode(data));
  }

  List<Map<String, dynamic>>? readPayments() {
    return _readList(_paymentsKey);
  }

  Future<void> writePayments(List<Map<String, dynamic>> data) async {
    await _prefs.setString(_paymentsKey, jsonEncode(data));
  }

  Map<String, dynamic>? readIncome() {
    final raw = _prefs.getString(_incomeKey);
    if (raw == null) {
      return null;
    }
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> writeIncome(Map<String, dynamic> data) async {
    await _prefs.setString(_incomeKey, jsonEncode(data));
  }

  List<Map<String, dynamic>>? _readList(String key) {
    final raw = _prefs.getString(key);
    if (raw == null) {
      return null;
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }
}
