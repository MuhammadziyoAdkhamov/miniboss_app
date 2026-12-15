import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/audit/presentation/audit_screen.dart';
import '../../features/brak/presentation/defects_screen.dart';
import '../../features/auth/domain/user.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/pin_screen.dart';
import '../../features/buyurtma/presentation/order_detail_screen.dart';
import '../../features/buyurtma/presentation/orders_screen.dart';
import '../../features/moliya/presentation/finance_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/ish_yozish/presentation/department_screen.dart';
import '../../features/ish_yozish/presentation/my_work_screen.dart';
import '../../features/ish_yozish/presentation/today_entries_screen.dart';
import '../../features/ish_yozish/domain/work_models.dart';
import '../../features/ish_yozish/presentation/work_screen.dart';
import '../../features/ombor/presentation/fabric_screen.dart';
import '../../features/xarajat/presentation/expenses_screen.dart';
import '../../features/oylik/presentation/my_salary_screen.dart';
import '../../features/oylik/presentation/history_screen.dart';
import '../../features/oylik/presentation/salary_screen.dart';
import '../../features/profil/presentation/profile_screen.dart';
import '../../features/sync/presentation/outbox_screen.dart';
import '../../features/sotuv/presentation/sale_screen.dart';
import '../../features/sotuv/presentation/customers_screen.dart';
import '../../features/sotuv/presentation/sales_screen.dart';
import '../../features/xodimlar/presentation/passwords_screen.dart';
import '../../features/xodimlar/presentation/permissions_screen.dart';
import '../../features/xodimlar/presentation/staff_screen.dart';
import '../../features/catalog/presentation/model_prices_screen.dart';
import '../../features/catalog/presentation/models_screen.dart';
import '../../features/catalog/presentation/photos_screen.dart';
import '../../features/ish_yozish/presentation/worker_history_screen.dart';
import '../../features/hisobot/presentation/analytics_screen.dart';
import '../../features/home/presentation/boss_overview.dart';
import 'routes.dart';

export 'routes.dart';

const _writers = {Role.bos, Role.admin, Role.boshqaruvchi};

const _access = <String, Set<Role>>{
  Routes.work: _writers,
  Routes.todayEntries: _writers,
  '/bolim': _writers,
  '/ishchi': _writers,
  '/bosqich': _writers,
  Routes.myWork: {Role.tikuvchi},
  Routes.sale: {Role.sotuvchi},
  Routes.sales: {Role.bos, Role.sotuvchi},
  Routes.customers: {Role.sotuvchi},
  Routes.fabric: {Role.bos, Role.admin, Role.boshqaruvchi, Role.omborchi},
  Routes.expenses: {Role.bos, Role.admin, Role.boshqaruvchi, Role.omborchi},
  Routes.salary: {Role.bos},
  Routes.history: {Role.bos, Role.admin, Role.boshqaruvchi},
  Routes.mySalary: {Role.sotuvchi, Role.tikuvchi},
  Routes.orders: {Role.bos, Role.admin, Role.sotuvchi, Role.boshqaruvchi},
  Routes.photos: {Role.bos, Role.admin, Role.boshqaruvchi},
  Routes.staff: {Role.bos, Role.admin, Role.boshqaruvchi},
  Routes.reports: {Role.bos},
  Routes.analytics: _writers,
  Routes.finance: {Role.bos},
  Routes.permissions: {Role.bos},
  Routes.passwords: {Role.bos},
  Routes.audit: {Role.bos},
  Routes.defects: {Role.bos, Role.admin, Role.boshqaruvchi},
  Routes.outbox: {
    Role.bos,
    Role.admin,
    Role.boshqaruvchi,
    Role.sotuvchi,
    Role.omborchi,
  },
  Routes.cutting: _writers,
  Routes.sewing: _writers,
  Routes.packaging: _writers,
  Routes.models: _writers,
  // '/filiallar/:id' ham shu qoida bilan (prefiks).
  Routes.branches: {Role.bos},
};

bool _allowed(String loc, Role role) {
  for (final e in _access.entries) {
    if (loc == e.key || loc.startsWith('${e.key}/')) {
      return e.value.contains(role);
    }
  }
  return true;
}

int _id(GoRouterState s) => int.tryParse(s.pathParameters['id'] ?? '') ?? 0;

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  const gates = {Routes.splash, Routes.login, Routes.pin, Routes.pinSetup};

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final loc = state.matchedLocation;
      return switch (ref.read(authProvider)) {
        AuthLoading() => loc == Routes.splash ? null : Routes.splash,
        AuthLoggedOut() => loc == Routes.login ? null : Routes.login,
        AuthLoggedIn(:final locked, :final needsPinSetup, :final user) =>
          locked
              ? (loc == Routes.pin ? null : Routes.pin)
              : needsPinSetup
              ? (loc == Routes.pinSetup ? null : Routes.pinSetup)
              : (gates.contains(loc) || !_allowed(loc, user.role)
                    ? Routes.home
                    : null),
      };
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: Routes.pin,
        builder: (_, _) => const PinScreen(mode: PinMode.unlock),
      ),
      GoRoute(
        path: Routes.pinSetup,
        builder: (_, _) => const PinScreen(mode: PinMode.setup),
      ),
      GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen()),
      GoRoute(path: Routes.work, builder: (_, _) => const WorkScreen()),
      GoRoute(
        path: Routes.todayEntries,
        builder: (_, _) => const TodayEntriesScreen(),
      ),
      GoRoute(
        path: Routes.departmentPattern,
        builder: (_, s) => DepartmentScreen(id: _id(s)),
      ),
      GoRoute(
        path: Routes.stagePattern,
        builder: (_, s) => WorkScreen(departmentId: _id(s)),
      ),
      GoRoute(
        path: Routes.workerHistoryPattern,
        builder: (_, s) => WorkerHistoryScreen(
          workerId: _id(s),
          fio: s.uri.queryParameters['fio'],
        ),
      ),
      GoRoute(path: Routes.myWork, builder: (_, _) => const MyWorkScreen()),
      GoRoute(path: Routes.sale, builder: (_, _) => const SaleScreen()),
      GoRoute(path: Routes.sales, builder: (_, _) => const SalesScreen()),
      GoRoute(
        path: Routes.customers,
        builder: (_, _) => const CustomersScreen(),
      ),
      GoRoute(path: Routes.fabric, builder: (_, _) => const FabricScreen()),
      GoRoute(path: Routes.expenses, builder: (_, _) => const ExpensesScreen()),
      GoRoute(path: Routes.salary, builder: (_, _) => const SalaryScreen()),
      GoRoute(path: Routes.history, builder: (_, _) => const HistoryScreen()),
      GoRoute(path: Routes.mySalary, builder: (_, _) => const MySalaryScreen()),
      GoRoute(path: Routes.orders, builder: (_, _) => const OrdersScreen()),
      GoRoute(
        path: Routes.orderPattern,
        builder: (_, s) => OrderDetailScreen(id: _id(s)),
      ),
      GoRoute(path: Routes.staff, builder: (_, _) => const StaffScreen()),
      GoRoute(path: Routes.reports, builder: (_, _) => const FinanceScreen()),
      GoRoute(
        path: Routes.analytics,
        builder: (_, _) => const AnalyticsScreen(),
      ),
      GoRoute(
        path: Routes.permissions,
        builder: (_, _) => const PermissionsScreen(),
      ),
      GoRoute(
        path: Routes.passwords,
        builder: (_, _) => const PasswordsScreen(),
      ),
      GoRoute(path: Routes.finance, builder: (_, _) => const FinanceScreen()),
      GoRoute(path: Routes.audit, builder: (_, _) => const AuditScreen()),
      GoRoute(path: Routes.defects, builder: (_, _) => const DefectsScreen()),
      GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen()),
      GoRoute(path: Routes.outbox, builder: (_, _) => const OutboxScreen()),
      GoRoute(
        path: Routes.cutting,
        builder: (_, _) => const StageWorkScreen(kind: StageKind.cutting),
      ),
      GoRoute(
        path: Routes.sewing,
        builder: (_, _) => const StageWorkScreen(kind: StageKind.sewing),
      ),
      GoRoute(
        path: Routes.packaging,
        builder: (_, _) => const StageWorkScreen(kind: StageKind.packaging),
      ),
      GoRoute(path: Routes.photos, builder: (_, _) => const PhotosScreen()),
      GoRoute(path: Routes.models, builder: (_, _) => const ModelsScreen()),
      GoRoute(
        path: Routes.modelPricesPattern,
        builder: (_, s) => ModelPricesScreen(modelId: _id(s)),
      ),
      GoRoute(path: Routes.branches, builder: (_, _) => const BranchesScreen()),
      GoRoute(
        path: Routes.branchPattern,
        builder: (_, s) => BranchScreen(id: _id(s)),
      ),
    ],
  );
});
