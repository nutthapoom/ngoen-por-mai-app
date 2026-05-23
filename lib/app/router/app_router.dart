import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/calendar/calendar_page.dart';
import '../../features/dashboard/dashboard_page.dart';
import '../../features/debt/debt_detail_page.dart';
import '../../features/debt/debt_form_page.dart';
import '../../features/debt/debt_list_page.dart';
import '../../features/report/report_page.dart';
import '../../features/settings/settings_page.dart';
import '../app_shell.dart';
import '../splash_screen.dart';

class AppRouter {
  AppRouter._();

  static final rootNavigatorKey = GlobalKey<NavigatorState>();
  static final shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/calendar',
                builder: (context, state) => const CalendarPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/debts',
                builder: (context, state) => const DebtListPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/report',
                builder: (context, state) => const ReportPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) => const SettingsPage(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/debt/add',
        builder: (context, state) => const DebtFormPage(),
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/debt/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DebtDetailPage(debtId: id);
        },
      ),
      GoRoute(
        parentNavigatorKey: rootNavigatorKey,
        path: '/debt/:id/edit',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return DebtFormPage(debtId: id);
        },
      ),
    ],
  );
}
