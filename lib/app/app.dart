import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import '../core/theme/app_theme.dart';
import '../data/repositories/local_finance_repository.dart';
import '../domain/repositories/finance_repository.dart';
import 'providers/app_provider.dart';
import 'router/app_router.dart';

class NgoenPorMaiApp extends StatelessWidget {
  const NgoenPorMaiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FinanceRepository>(
          create: (_) => LocalFinanceRepository(),
        ),
        ChangeNotifierProvider<AppProvider>(
          create: (context) =>
              AppProvider(context.read<FinanceRepository>())..initialize(),
        ),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'เงินพอมั้ย',
        theme: AppTheme.lightTheme,
        locale: const Locale('th'),
        supportedLocales: const [Locale('th')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: AppRouter.router,
      ),
    );
  }
}
