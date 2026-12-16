import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/production/presentation/cash_screen.dart';
import '../features/production/presentation/stage_board_screen.dart';
import '../features/production/presentation/worker_work_screen.dart';
import '../core/auth/permissions.dart';
import '../core/auth/session.dart';
import '../core/auth/user.dart';
import '../core/domain/stage.dart';
import '../features/activity/presentation/activity_screen.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/auth/presentation/profile_screen.dart';
import '../features/batches/presentation/batch_detail_screen.dart';
import '../features/batches/presentation/batches_screen.dart';
import '../features/expenses/presentation/expenses_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/models/presentation/models_screen.dart';
import '../features/payroll/presentation/payroll_screen.dart';
import '../features/raw_materials/presentation/raw_materials_screen.dart';
import '../features/sales/presentation/clients_screen.dart';
import '../features/sales/presentation/sales_screen.dart';
import '../features/sales/presentation/seller_stock_screen.dart';
import '../features/sales/presentation/stock_screen.dart';
import '../features/stats/presentation/stats_screen.dart';
import '../features/users/presentation/users_screen.dart';
import '../features/workers/presentation/workers_screen.dart';
import 'app_shell.dart';

class _RouterRefresh extends ChangeNotifier {
  void ping() => notifyListeners();
}

/// Redirect qoidasi (testlarda ham ishlatiladi).
@visibleForTesting
String? redirectFor({
  required AsyncValue<User?> session,
  required String location,
}) {
  final path = Uri.parse(location).path;
  if (!session.hasValue) {
    return path == '/splash' ? null : '/splash';
  }
  final user = session.value;
  if (user == null) return path == '/login' ? null : '/login';
  final home = homeFor(user.role).path;
  if (path == '/login' || path == '/splash' || path == '/') return home;
  if (path == '/more') return null;
  final section = sectionForLocation(path);
  if (section == null || !canAccess(user.role, section)) return home;
  return null;
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh();
  ref.listen(sessionProvider, (_, _) => refresh.ping());
  ref.onDispose(refresh.dispose);

  Page<void> fade(Widget child, GoRouterState s) =>
      NoTransitionPage(key: s.pageKey, child: child);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) => redirectFor(
      session: ref.read(sessionProvider),
      location: state.uri.toString(),
    ),
    routes: [
      GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
      GoRoute(path: '/login', builder: (_, _) => const LoginScreen()),
      ShellRoute(
        builder: (context, state, child) =>
            AppShell(location: state.uri.path, child: child),
        routes: [
          GoRoute(
            path: '/home',
            pageBuilder: (_, s) => fade(const HomeScreen(), s),
          ),
          GoRoute(
            path: '/more',
            pageBuilder: (_, s) => fade(const MoreScreen(), s),
          ),
          GoRoute(
            path: '/stats',
            pageBuilder: (_, s) => fade(const StatsScreen(), s),
          ),
          GoRoute(
            path: '/batches',
            pageBuilder: (_, s) => fade(
              BatchesScreen(
                stage: Stage.tryParse(s.uri.queryParameters['stage']),
              ),
              s,
            ),
            routes: [
              GoRoute(
                path: 'stage/:stage',
                builder: (_, s) => StageBoardScreen(
                  stage: Stage.parse(s.pathParameters['stage'] ?? ''),
                ),
                routes: [
                  GoRoute(
                    path: 'worker/:worker',
                    builder: (_, s) => WorkerWorkScreen(
                      stage: Stage.parse(s.pathParameters['stage'] ?? ''),
                      workerId:
                          int.tryParse(s.pathParameters['worker'] ?? '') ?? 0,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: ':id',
                builder: (_, s) => BatchDetailScreen(
                  id: int.tryParse(s.pathParameters['id'] ?? '') ?? 0,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/warehouse',
            pageBuilder: (_, s) => fade(const WarehouseScreen(), s),
          ),
          GoRoute(
            path: '/money',
            pageBuilder: (_, s) => fade(const MoneyScreen(), s),
          ),
          GoRoute(
            path: '/raw-materials',
            pageBuilder: (_, s) => fade(const RawMaterialsScreen(), s),
          ),
          GoRoute(
            path: '/expenses',
            pageBuilder: (_, s) => fade(const ExpensesScreen(), s),
          ),
          GoRoute(
            path: '/stock',
            pageBuilder: (_, s) => fade(const StockScreen(), s),
          ),
          GoRoute(
            path: '/workers',
            pageBuilder: (_, s) => fade(const WorkersScreen(), s),
          ),
          GoRoute(
            path: '/models',
            pageBuilder: (_, s) => fade(const ModelsScreen(), s),
          ),
          GoRoute(
            path: '/payroll',
            pageBuilder: (_, s) => fade(const PayrollScreen(), s),
          ),
          GoRoute(
            path: '/sales',
            pageBuilder: (_, s) => fade(const SalesScreen(), s),
          ),
          GoRoute(
            path: '/seller-stock',
            pageBuilder: (_, s) => fade(const SellerStockScreen(), s),
          ),
          GoRoute(
            path: '/clients',
            pageBuilder: (_, s) => fade(const ClientsScreen(), s),
          ),
          GoRoute(
            path: '/users',
            pageBuilder: (_, s) => fade(const UsersScreen(), s),
          ),
          GoRoute(
            path: '/cash',
            pageBuilder: (_, s) => fade(const CashScreen(), s),
          ),
          GoRoute(
            path: '/activity',
            pageBuilder: (_, s) => fade(const ActivityScreen(), s),
          ),
          GoRoute(
            path: '/profile',
            pageBuilder: (_, s) => fade(const ProfileScreen(), s),
          ),
        ],
      ),
    ],
  );
});
