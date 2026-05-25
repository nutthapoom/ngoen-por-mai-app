import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/debt.dart';
import '../models/income.dart';
import '../models/payment.dart';

/// Abstraction for future Google Sheets sync.
abstract class GoogleSheetsService {
  Future<bool> isConnected();

  Future<void> connect();

  Future<void> disconnect();

  Future<void> pushDebts(List<Debt> debts);

  Future<void> pushPayments(List<Payment> payments);

  Future<void> pushIncome(Income income);

  Future<List<Debt>> pullDebts();

  Future<List<Payment>> pullPayments();

  Future<Income?> pullIncome(String month);
}

class GoogleSheetsException implements Exception {
  const GoogleSheetsException(this.message);

  final String message;

  @override
  String toString() => message;
}

class GoogleAppsScriptSheetsService implements GoogleSheetsService {
  GoogleAppsScriptSheetsService({SharedPreferences? prefs, http.Client? client})
    : _prefsFuture = prefs != null
          ? Future.value(prefs)
          : SharedPreferences.getInstance(),
      _client = client ?? http.Client();

  static const _endpointKey = 'google_sheets_web_app_url_v1';
  static const defaultEndpointUrl =
      'https://script.google.com/macros/s/AKfycbyiyhdqgplhOtcgZN8pbGNsyJIT03O40VuTIUTeSxjdFi0o0fg1_eArHDgBXxlEAGbHyA/exec';

  final Future<SharedPreferences> _prefsFuture;
  final http.Client _client;

  Future<String?> getEndpointUrl() async {
    final prefs = await _prefsFuture;
    return prefs.getString(_endpointKey) ?? defaultEndpointUrl;
  }

  Future<void> saveEndpointUrl(String url) async {
    final normalized = url.trim();
    final uri = Uri.tryParse(normalized);
    if (normalized.isEmpty ||
        uri == null ||
        !uri.hasScheme ||
        uri.host.isEmpty) {
      throw const GoogleSheetsException(
        'URL ของ Google Apps Script ไม่ถูกต้อง',
      );
    }

    final prefs = await _prefsFuture;
    await prefs.setString(_endpointKey, normalized);
  }

  @override
  Future<bool> isConnected() async {
    try {
      final response = await _get({'action': 'ping'});
      return response['ok'] == true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> connect() async {
    final connected = await isConnected();
    if (!connected) {
      throw const GoogleSheetsException('เชื่อมต่อ Google Sheets ไม่สำเร็จ');
    }
  }

  @override
  Future<void> disconnect() async {
    final prefs = await _prefsFuture;
    await prefs.remove(_endpointKey);
  }

  @override
  Future<void> pushDebts(List<Debt> debts) async {
    await _post({
      'action': 'replace',
      'sheet': 'debts',
      'rows': debts.map((debt) => debt.toJson()).toList(),
    });
  }

  @override
  Future<void> pushPayments(List<Payment> payments) async {
    await _post({
      'action': 'replace',
      'sheet': 'payments',
      'rows': payments.map((payment) => payment.toJson()).toList(),
    });
  }

  @override
  Future<void> pushIncome(Income income) async {
    await _post({
      'action': 'upsert',
      'sheet': 'incomes',
      'row': income.toJson(),
      'key': 'month',
    });
  }

  @override
  Future<List<Debt>> pullDebts() async {
    final response = await _get({'action': 'list', 'sheet': 'debts'});
    final rows = _rowsFromResponse(response);
    return rows.map(Debt.fromJson).toList();
  }

  @override
  Future<List<Payment>> pullPayments() async {
    final response = await _get({'action': 'list', 'sheet': 'payments'});
    final rows = _rowsFromResponse(response);
    return rows.map(Payment.fromJson).toList();
  }

  @override
  Future<Income?> pullIncome(String month) async {
    final response = await _get({
      'action': 'list',
      'sheet': 'incomes',
      'month': month,
    });
    final rows = _rowsFromResponse(response);
    if (rows.isEmpty) {
      return null;
    }
    return Income.fromJson(rows.first);
  }

  Future<Map<String, dynamic>> _get(Map<String, String> query) async {
    final uri = await _endpointUri(query);
    final response = await _client.get(uri);
    return _decodeResponse(response);
  }

  Future<Map<String, dynamic>> _post(Map<String, dynamic> body) async {
    final uri = await _endpointUri();
    final response = await _client.post(
      uri,
      headers: {'content-type': 'application/json'},
      body: jsonEncode(body),
    );
    return _decodeResponse(response);
  }

  Future<Uri> _endpointUri([Map<String, String>? query]) async {
    final rawUrl = await getEndpointUrl();
    if (rawUrl == null || rawUrl.isEmpty) {
      throw const GoogleSheetsException(
        'ยังไม่ได้ตั้งค่า Google Apps Script URL',
      );
    }

    final uri = Uri.parse(rawUrl);
    return uri.replace(
      queryParameters: {...uri.queryParameters, if (query != null) ...query},
    );
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      if (response.statusCode == 401 || response.statusCode == 403) {
        throw const GoogleSheetsException(
          'Google Sheets ยังไม่เปิดสิทธิ์ Web App ให้ใช้งานจากแอป',
        );
      }

      throw GoogleSheetsException(
        'Google Sheets ตอบกลับ ${response.statusCode}',
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    if (decoded['ok'] != true) {
      throw GoogleSheetsException(
        decoded['error'] as String? ?? 'Google Sheets API ทำงานไม่สำเร็จ',
      );
    }
    return decoded;
  }

  List<Map<String, dynamic>> _rowsFromResponse(Map<String, dynamic> response) {
    final rows = response['rows'] as List<dynamic>? ?? const [];
    return rows.map((row) => Map<String, dynamic>.from(row as Map)).toList();
  }
}

/// Mock implementation - no network calls.
class MockGoogleSheetsService implements GoogleSheetsService {
  bool _connected = false;

  @override
  Future<bool> isConnected() async => _connected;

  @override
  Future<void> connect() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    _connected = true;
  }

  @override
  Future<void> disconnect() async {
    _connected = false;
  }

  @override
  Future<void> pushDebts(List<Debt> debts) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> pushPayments(List<Payment> payments) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> pushIncome(Income income) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<List<Debt>> pullDebts() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return [];
  }

  @override
  Future<List<Payment>> pullPayments() async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return [];
  }

  @override
  Future<Income?> pullIncome(String month) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return null;
  }
}
