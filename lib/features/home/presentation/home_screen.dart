import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/branch_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../moliya/data/finance_repository.dart';
import '../../ombor/data/fabric_repository.dart';
import '../../oylik/data/salary_repository.dart';
import '../../sotuv/data/sale_repository.dart';
import '../../xarajat/data/expense_repository.dart';
import '../../xodimlar/data/staff_repository.dart';
import 'boss_overview.dart';
import 'sections/branch_dashboard.dart';
import 'sections/home_rows.dart';
import 'sections/manager_section.dart';
import 'sections/seller_section.dart';
import 'sections/stage_chain.dart';
import 'sections/storekeeper_section.dart';
import 'sections/tailor_section.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authProvider);
    if (state is! AuthLoggedIn) return const SizedBox.shrink();
    final user = state.user;
    return AppShell(
      // Bos sahifasida aniq sana (yili bilan) tanadagi sarlavhada —
      // tepada takrorlanmaydi.
      title: user.role == Role.bos
          ? context.l10n.appTitle
          : dayHeading(context, tashkentToday()),
      activePath: Routes.home,
      child: PageList(
        spacing: kHomeGap,
        onRefresh: () => _refresh(ref),
        children: [
          if (ref.watch(syncProvider.select((s) => s.rejectedCount))
              case final n when n > 0)
            _RejectedBanner(
              n,
              // Navbat sahifasi tikuvchiga yopiq (router _access).
              canOpen: user.role != Role.tikuvchi,
            ),
          // Har rolda eng muhimi tepada: boshqaruvchi/admin — bosqichlar
          // zanjiri, sotuvchi — "Sotish", tikuvchi — o'z ishi va oyligi.
          ...switch (user.role) {
            Role.bos => const [BossOverview()],
            Role.admin => const [
              StageChain(),
              // Admin ham asosiy boshqaruvchi kabi filiallar kesimini ko'radi.
              // Oylik serverda adminga yopiq (403) — tugmasiz.
              BranchDashboard(salary: false),
              ManagerList(admin: true),
            ],
            Role.boshqaruvchi => [
              if (user.branch case final b?) BranchBadge(branch: b),
              const StageChain(),
              const BranchSalary(),
              const ManagerList(admin: false),
            ],
            Role.sotuvchi => const [SellerSection()],
            Role.omborchi => const [StorekeeperSection()],
            Role.tikuvchi => [TailorSection(workerId: user.id)],
          },
        ],
      ),
    );
  }

  void _refresh(WidgetRef ref) {
    ref.invalidate(allDepartmentDaysProvider);
    ref.invalidate(stockChainProvider);
    ref.invalidate(salesProvider);
    ref.invalidate(stockProvider);
    ref.invalidate(ordersProvider);
    ref.invalidate(periodsProvider);
    ref.invalidate(writtenTodayProvider);
    ref.invalidate(fabricsProvider);
    ref.invalidate(expensesProvider);
    ref.invalidate(branchesProvider);
    ref.invalidate(staffProvider);
    ref.invalidate(salaryReportProvider);
    ref.invalidate(financeProvider);
    ref.invalidate(previousSalesProvider);
    ref.invalidate(allEntriesProvider);
  }
}

/// Server rad etgan (yuborilmagan) yozuvlar bor bo'lsa — qizil ogohlantirish.
class _RejectedBanner extends StatelessWidget {
  const _RejectedBanner(this.n, {required this.canOpen});
  final int n;
  final bool canOpen;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appPalette.danger,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: canOpen ? () => context.push(Routes.outbox) : null,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Row(
            children: [
              const Icon(
                CupertinoIcons.exclamationmark_triangle_fill,
                color: Colors.white,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  context.l10n.rejectedBanner(n),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: AppFont.body,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
