import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:quy_dao/core/router/app_routes.dart';
import 'package:quy_dao/features/auth/application/session.dart';
import 'package:quy_dao/features/auth/presentation/setup_screen.dart';
import 'package:quy_dao/features/auth/presentation/splash_screen.dart';
import 'package:quy_dao/features/auth/presentation/welcome_screen.dart';
import 'package:quy_dao/features/guide/presentation/guide_screen.dart';
import 'package:quy_dao/features/home/presentation/app_shell.dart';
import 'package:quy_dao/features/home/presentation/overview_screen.dart';
import 'package:quy_dao/features/recurring/presentation/fixed_expenses_screen.dart';
import 'package:quy_dao/features/recurring/presentation/installment_detail_screen.dart';
import 'package:quy_dao/features/recurring/presentation/installments_screen.dart';
import 'package:quy_dao/features/recurring/presentation/recurring_screen.dart';
import 'package:quy_dao/features/reports/presentation/reports_screen.dart';
import 'package:quy_dao/features/savings/presentation/goal_detail_screen.dart';
import 'package:quy_dao/features/savings/presentation/savings_screen.dart';
import 'package:quy_dao/features/settings/presentation/categories_screen.dart';
import 'package:quy_dao/features/settings/presentation/settings_screen.dart';
import 'package:quy_dao/features/settings/presentation/wallets_screen.dart';
import 'package:quy_dao/features/transactions/presentation/transactions_screen.dart';

const Set<String> _entryRoutes = <String>{
  AppRoutes.splash,
  AppRoutes.welcome,
  AppRoutes.setup,
};

/// Nơi người dùng phải đến theo [status], `null` nếu được ở lại [location].
String? redirectForSession(SessionStatus status, String location) {
  final required = switch (status) {
    SessionStatus.loading || SessionStatus.error => AppRoutes.splash,
    SessionStatus.signedOut => AppRoutes.welcome,
    SessionStatus.needsSetup => AppRoutes.setup,
    SessionStatus.ready => null,
  };
  if (required == null) {
    return _entryRoutes.contains(location) ? AppRoutes.overview : null;
  }
  // Hướng dẫn xem được cả khi chưa đăng nhập.
  final isPublicGuide =
      status == SessionStatus.signedOut && location == AppRoutes.guide;
  return location == required || isPublicGuide ? null : required;
}

final routerProvider = Provider<GoRouter>((ref) {
  final sessionChanges = ValueNotifier<SessionStatus>(
    ref.read(sessionProvider),
  );
  ref.listen(sessionProvider, (_, status) => sessionChanges.value = status);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: sessionChanges,
    redirect: (context, state) =>
        redirectForSession(sessionChanges.value, state.uri.path),
    routes: <RouteBase>[
      _route(AppRoutes.splash, const SplashScreen()),
      _route(AppRoutes.welcome, const WelcomeScreen()),
      _route(AppRoutes.setup, const SetupScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(navigationShell: shell),
        branches: <StatefulShellBranch>[
          _branch(AppRoutes.overview, const OverviewScreen()),
          _branch(AppRoutes.transactions, const TransactionsScreen()),
          _branch(AppRoutes.fixedExpenses, const FixedExpensesScreen()),
          _branch(AppRoutes.savings, const SavingsScreen()),
        ],
      ),
      _route(AppRoutes.reports, const ReportsScreen()),
      _route(AppRoutes.guide, const GuideScreen()),
      _route(AppRoutes.settings, const SettingsScreen()),
      _route(AppRoutes.wallets, const WalletsScreen()),
      _route(AppRoutes.categories, const CategoriesScreen()),
      _route(AppRoutes.recurring, const RecurringScreen()),
      _route(AppRoutes.installments, const InstallmentsScreen()),
      GoRoute(
        path: AppRoutes.installmentDetailPattern,
        builder: (context, state) => InstallmentDetailScreen(
          recurringId: state.pathParameters['recurringId']!,
        ),
      ),
      GoRoute(
        path: AppRoutes.goalDetailPattern,
        builder: (context, state) =>
            GoalDetailScreen(goalId: state.pathParameters['goalId']!),
      ),
    ],
  );
  ref
    ..onDispose(router.dispose)
    ..onDispose(sessionChanges.dispose);
  return router;
}, name: 'routerProvider');

GoRoute _route(String path, Widget screen) =>
    GoRoute(path: path, builder: (context, state) => screen);

StatefulShellBranch _branch(String path, Widget screen) =>
    StatefulShellBranch(routes: <RouteBase>[_route(path, screen)]);
