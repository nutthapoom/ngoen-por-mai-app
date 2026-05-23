import 'package:flutter/material.dart';

import 'app_shell.dart';
import '../core/theme/app_theme.dart';

class NgoenPorMaiApp extends StatelessWidget {
  const NgoenPorMaiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      title: 'เงินพอมั้ย',

      theme: AppTheme.lightTheme,

      home: const AppShell(),
    );
  }
}
