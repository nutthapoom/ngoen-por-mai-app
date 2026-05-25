import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../app/providers/app_provider.dart';
import '../../core/theme/app_colors.dart';
import '../../data/services/google_sheets_service.dart';
import '../../shared/widgets/app_card.dart';
import '../../shared/widgets/loading_overlay.dart';
import '../../shared/widgets/page_header.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _incomeController = TextEditingController();
  final _sheetsUrlController = TextEditingController();
  final _sheetsService = GoogleAppsScriptSheetsService();
  bool _notificationsEnabled = true;
  bool _sheetsConnected = false;
  bool _connecting = false;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final income = context.read<AppProvider>().currentIncome?.amount;
      if (income != null) {
        _incomeController.text = income.toStringAsFixed(0);
      }
      _loadSheetsConnection();
    });
  }

  @override
  void dispose() {
    _incomeController.dispose();
    _sheetsUrlController.dispose();
    super.dispose();
  }

  Future<void> _loadSheetsConnection() async {
    final endpoint = await _sheetsService.getEndpointUrl();
    if (!mounted) {
      return;
    }

    _sheetsUrlController.text = endpoint ?? '';
    if (endpoint == null || endpoint.isEmpty) {
      return;
    }

    final connected = await _sheetsService.isConnected();
    if (!mounted) {
      return;
    }
    setState(() => _sheetsConnected = connected);
  }

  Future<void> _saveIncome() async {
    final amount = double.tryParse(_incomeController.text.trim());
    if (amount == null) {
      _showMessage('กรุณากรอกรายได้ที่ถูกต้อง');
      return;
    }

    await context.read<AppProvider>().setMonthlyIncome(amount);
    _showMessage('บันทึกรายได้รายเดือนแล้ว');
  }

  Future<void> _toggleSheets() async {
    setState(() => _connecting = true);

    if (_sheetsConnected) {
      await _sheetsService.disconnect();
      setState(() {
        _sheetsConnected = false;
        _connecting = false;
      });
      _showMessage('ยกเลิกการเชื่อมต่อ Google Sheets');
      return;
    }

    try {
      await _sheetsService.saveEndpointUrl(_sheetsUrlController.text);
      await _sheetsService.connect();
      final connected = await _sheetsService.isConnected();
      setState(() {
        _sheetsConnected = connected;
        _connecting = false;
      });
      _showMessage('เชื่อมต่อ Google Sheets สำเร็จ');
    } catch (error) {
      setState(() => _connecting = false);
      _showMessage(error.toString());
    }
  }

  Future<void> _uploadToSheets() async {
    await _syncSheets(() async {
      await context.read<AppProvider>().uploadToGoogleSheets(_sheetsService);
      _showMessage('ส่งข้อมูลขึ้น Google Sheets แล้ว');
    });
  }

  Future<void> _downloadFromSheets() async {
    await _syncSheets(() async {
      await context.read<AppProvider>().downloadFromGoogleSheets(
        _sheetsService,
      );
      _showMessage('ดึงข้อมูลจาก Google Sheets แล้ว');
    });
  }

  Future<void> _syncSheets(Future<void> Function() action) async {
    if (!_sheetsConnected) {
      _showMessage('กรุณาเชื่อมต่อ Google Sheets ก่อน');
      return;
    }

    setState(() => _syncing = true);
    try {
      await action();
    } catch (error) {
      _showMessage(error.toString());
    } finally {
      if (mounted) {
        setState(() => _syncing = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: LoadingOverlay(),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: [
                const PageHeader(
                  title: 'ตั้งค่า',
                  subtitle: 'จัดการรายได้และการเชื่อมต่อ',
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'รายได้รายเดือน',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _incomeController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          hintText: 'เช่น 80000',
                          suffixText: 'บาท',
                          filled: true,
                          fillColor: Color(0xFFF8FAFC),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _saveIncome,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primary,
                          ),
                          child: const Text('บันทึกรายได้'),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('การแจ้งเตือน'),
                    subtitle: const Text('เตรียมรองรับแจ้งเตือนก่อนถึงกำหนด'),
                    value: _notificationsEnabled,
                    onChanged: (value) {
                      setState(() => _notificationsEnabled = value);
                      _showMessage('บันทึกการตั้งค่าแจ้งเตือน (ตัวอย่าง)');
                    },
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('เชื่อมต่อ Google Sheets'),
                        subtitle: Text(
                          _sheetsConnected
                              ? 'เชื่อมต่อแล้ว'
                              : 'ใช้ Web App URL ที่ตั้งค่าไว้',
                        ),
                        trailing: _connecting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : FilledButton(
                                onPressed: _toggleSheets,
                                child: Text(
                                  _sheetsConnected ? 'ยกเลิก' : 'เชื่อมต่อ',
                                ),
                              ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _sheetsUrlController,
                        enabled: !_sheetsConnected && !_connecting,
                        keyboardType: TextInputType.url,
                        decoration: const InputDecoration(
                          hintText: 'https://script.google.com/macros/s/...',
                          filled: true,
                          fillColor: Color(0xFFF8FAFC),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _syncing ? null : _uploadToSheets,
                              icon: const Icon(Icons.cloud_upload_outlined),
                              label: const Text('ส่งขึ้น'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: _syncing ? null : _downloadFromSheets,
                              icon: const Icon(Icons.cloud_download_outlined),
                              label: const Text('ดึงลง'),
                            ),
                          ),
                        ],
                      ),
                      if (_syncing) ...[
                        const SizedBox(height: 12),
                        const LinearProgressIndicator(),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                AppCard(
                  onTap: () {
                    _showMessage('ฟีเจอร์ส่งออก CSV จะพร้อมใช้งานเร็วๆ นี้');
                  },
                  child: const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.file_download_outlined),
                    title: Text('ส่งออก CSV'),
                    subtitle: Text('ดาวน์โหลดรายการหนี้และการชำระ'),
                    trailing: Icon(Icons.chevron_right_rounded),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
