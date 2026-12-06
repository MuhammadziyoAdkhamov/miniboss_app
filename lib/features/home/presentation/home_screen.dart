import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/data/branch_repository.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/router/routes.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../xarajat/data/expense_repository.dart';
import '../../xarajat/domain/expense_models.dart';
import '../../xarajat/presentation/expenses_screen.dart';
import '../../xodimlar/data/staff_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../buyurtma/domain/order_models.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/stock_chain.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../../ombor/data/fabric_repository.dart';
import '../../ombor/domain/fabric_models.dart';
import '../../oylik/data/salary_repository.dart';
import '../../sotuv/data/sale_repository.dart';
import '../../sotuv/domain/sale_models.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(authProvider);
    if (state is! AuthLoggedIn) return const SizedBox.shrink();
    final user = state.user;
    return AppShell(
      title: dayHeading(context, tashkentToday()),
      activePath: Routes.home,
      child: PageList(
        spacing: 22,
        onRefresh: () => _refresh(ref),
        children: [
          if (ref.watch(syncProvider.select((s) => s.rejectedCount))
              case final n when n > 0)
            _RejectedBanner(n),
          ...switch (user.role) {
            Role.bos => [
              const _ChainGrid(),
              const _BossToday(),
              const _BranchSection(),
              const _SalarySection(),
              const _BossLinks(),
            ],
            Role.admin => [
              if (user.branch != null) _BranchBadge(branch: user.branch!),
              const _ChainGrid(),
              const _ManagerList(admin: true),
            ],
            Role.boshqaruvchi => [
              if (user.branch != null) _BranchBadge(branch: user.branch!),
              const _ChainGrid(),
              const _BranchSalary(),
              const _ManagerList(admin: false),
            ],
            Role.sotuvchi => const [_SellerSection()],
            Role.omborchi => [
              GroupSection(
                children: [
                  _expensesRow(context, ref),
                  _fabricRow(context, ref),
                ],
              ),
              GoldButton(
                label: context.l10n.addPurchase,
                icon: CupertinoIcons.cart_badge_plus,
                onPressed: () => openExpenseForm(context),
              ),
            ],
            Role.tikuvchi => [_TailorSection(workerId: user.id)],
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
  }
}

/// Server rad etgan (yuborilmagan) yozuvlar bor bo'lsa — qizil ogohlantirish.
class _RejectedBanner extends StatelessWidget {
  const _RejectedBanner(this.n);
  final int n;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.appPalette.danger,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.outbox),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(
                CupertinoIcons.exclamationmark_triangle_fill,
                color: Colors.white,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  context.l10n.rejectedBanner(n),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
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

/// Asosiy bo'limlar: Tikuv, Bichuv, Upakovka (bo'lim id → marshrut).
const _stageRoutes = {
  StageKind.cutting: Routes.cutting,
  StageKind.sewing: Routes.sewing,
  StageKind.packaging: Routes.packaging,
};

/// Asosiy uch bosqich (bo'lim ID'si filialga qarab har xil).
List<(StageKind, DepartmentDay)> _stagesOf(List<DepartmentDay> days) {
  final found = mainStages([for (final d in days) d.department]);
  return [
    for (final kind in StageKind.values)
      if (found[kind] case final dep?)
        (kind, days.firstWhere((d) => d.department.id == dep.id)),
  ];
}

/// Filial → boshqaruvchi (yozuvni kim yozgani).

(IconData, Color) _stageStyle(StageKind kind) => switch (kind) {
  StageKind.cutting => (CupertinoIcons.scissors, AppColors.orange),
  StageKind.sewing => (Icons.checkroom, AppColors.blue),
  StageKind.packaging => (CupertinoIcons.cube_box_fill, AppColors.green),
};

int _otherTotal(List<DepartmentDay> days) {
  final mainIds = {for (final s in _stagesOf(days)) s.$2.department.id};
  return days
      .where((d) => !mainIds.contains(d.department.id))
      .fold<int>(0, (a, d) => a + d.total);
}

GroupRow _otherRow(BuildContext context, List<DepartmentDay> days) => GroupRow(
  icon: Icons.precision_manufacturing_outlined,
  iconColor: AppColors.indigo,
  title: context.l10n.otherDepartments,
  value: context.l10n.pcsShort(_otherTotal(days)),
  onTap: () => context.push(Routes.work),
);

GroupRow _fabricRow(BuildContext context, WidgetRef ref) {
  final l = context.l10n;
  final fabrics = ref.watch(fabricsProvider).value ?? const <Fabric>[];
  final kg = fabrics
      .where((f) => f.unit == 'kg')
      .fold<Decimal>(Decimal.zero, (a, f) => a + f.stock);
  return GroupRow(
    icon: CupertinoIcons.cube_box_fill,
    iconColor: AppColors.orange,
    title: l.warehouse,
    subtitle: l.inStock,
    value: fabrics.isEmpty ? null : '${fmtNum(kg)} ${l.kg}',
    onTap: () => context.go(Routes.fabric),
  );
}

/// Bugungi bozorlik (omborchi xarajatlari) jami.
GroupRow _expensesRow(BuildContext context, WidgetRef ref) {
  final l = context.l10n;
  final list = ref.watch(expensesProvider(ExpensePeriod.day)).value;
  return GroupRow(
    icon: CupertinoIcons.cart_fill,
    iconColor: AppColors.red,
    title: l.purchases,
    subtitle: l.today,
    value: list == null ? null : somText(context, expenseTotal(list)),
    onTap: () => context.go(Routes.expenses),
  );
}

GroupRow _ordersRow(BuildContext context, WidgetRef ref) {
  final l = context.l10n;
  final today = tashkentToday();
  final orders = ref.watch(ordersProvider).value ?? const <Order>[];
  final active = orders
      .where(
        (o) =>
            o.status == OrderStatus.jarayonda || o.status == OrderStatus.yangi,
      )
      .toList();
  final overdue = active.where((o) => o.isOverdue(today)).length;
  return GroupRow(
    icon: CupertinoIcons.doc_text_fill,
    iconColor: AppColors.blue,
    title: l.orders,
    subtitle: overdue > 0 ? l.overdueOrders(overdue) : null,
    value: active.isEmpty ? null : '${active.length}',
    valueColor: overdue > 0
        ? context.appPalette.danger
        : context.appPalette.text,
    onTap: () => context.go(Routes.orders),
  );
}

List<SaleRecord> _salesToday(WidgetRef ref) {
  final today = tashkentToday();
  return (ref.watch(salesProvider).value ?? const <SaleRecord>[])
      .where((s) => s.date == today)
      .toList();
}

/// Bosqich kartochkasi bosilganda ochiladigan ish yozish sahifasi.
String _chainRoute(ChainStep step) => switch (step) {
  ChainStep.cutting => Routes.cutting,
  ChainStep.sewing => Routes.sewing,
  _ => Routes.packaging,
};

(IconData, Color) _chainStyle(ChainStep step) => switch (step) {
  ChainStep.cutting => (CupertinoIcons.scissors, AppColors.orange),
  ChainStep.sewing => (Icons.checkroom, AppColors.blue),
  ChainStep.smallStore => (Icons.warehouse_rounded, const Color(0xFF5E7A9A)),
  ChainStep.cleaning => (Icons.cleaning_services_rounded, AppColors.purple),
  ChainStep.ironing => (Icons.iron_rounded, AppColors.teal),
  ChainStep.packaging => (CupertinoIcons.cube_box_fill, AppColors.green),
};

/// Bo'limlar zanjiri: har bosqichda turgan mol (keyingi bosqich hali
/// olmagani), pastida asosiy ombor. Bosilsa — shu bosqichga ish yozish.
class _ChainGrid extends ConsumerWidget {
  const _ChainGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return AsyncValueView(
      value: ref.watch(stockChainProvider),
      onRetry: () => ref.invalidate(stockChainProvider),
      builder: (chain) {
        // Ortiqcha qatori bo'lsa, hamma kartochka bir xil balandroq.
        final tileHeight = chain.steps.any((b) => b.over > 0) ? 180.0 : 150.0;
        final tiles = [
          for (final s in chain.steps)
            if (_chainStyle(s.step) case (final icon, final color))
              _ChainTile(
                icon: icon,
                color: color,
                title: s.step == ChainStep.cutting
                    ? l.cutStock
                    : context.tr(s.department.baseName),
                value: l.pcsShort(s.balance),
                today: s.today > 0 ? l.todayPlus(s.today) : null,
                over: s.over > 0 ? l.overBy(s.over) : null,
                height: tileHeight,
                onTap: () => context.push(_chainRoute(s.step)),
              ),
        ];
        return Column(
          children: [
            TileGrid(phoneColumns: tiles.length <= 4 ? 2 : 3, children: tiles),
            if (tiles.isNotEmpty) const SizedBox(height: 10),
            _MainStoreBar(chain: chain),
          ],
        );
      },
    );
  }
}

class _ChainTile extends StatelessWidget {
  const _ChainTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.value,
    required this.onTap,
    required this.height,
    this.today,
    this.over,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String value;
  final String? today;
  final String? over;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: Material(
      color: color,
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 30, color: Colors.white),
                  const SizedBox(height: 6),
                  _fit(title, 18, FontWeight.w600),
                  const SizedBox(height: 4),
                  _fit(value, 24, FontWeight.w800),
                  if (today != null) _fit(today!, 14, FontWeight.w500),
                  if (over != null) ...[
                    const SizedBox(height: 6),
                    _OverPill(over!),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _fit(String text, double size, FontWeight weight) => FittedBox(
  fit: BoxFit.scaleDown,
  child: Text(
    text,
    maxLines: 1,
    style: TextStyle(fontSize: size, fontWeight: weight, color: Colors.white),
  ),
);

/// Qizil "N та ортиқча": bosqichga oldingisidan kelganidan ko'p yozilgan.
class _OverPill extends StatelessWidget {
  const _OverPill(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      text,
      maxLines: 1,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w700,
        color: AppColors.red,
      ),
    ),
  );
}

/// Asosiy ombor: server qoldig'i; server bermasa — qadoqlangan minus sotilgan.
class _MainStoreBar extends ConsumerWidget {
  const _MainStoreBar({required this.chain});
  final StockChain chain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final stock = ref.watch(stockProvider).value;
    final int inStore;
    if (stock != null) {
      inStore = stock.fold(0, (a, r) => a + r.quantity);
    } else {
      final sales = ref.watch(salesProvider).value ?? const <SaleRecord>[];
      final sold = sales.fold(0, (a, s) => a + s.quantity);
      inStore = (chain.packed - sold).clamp(0, chain.packed);
    }
    return Material(
      color: const Color(0xFF1C1F4A),
      borderRadius: BorderRadius.circular(22),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push(Routes.packaging),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              const Icon(
                Icons.warehouse_rounded,
                size: 34,
                color: Colors.white,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _fit(l.mainStore, 20, FontWeight.w600),
                    if (chain.packedToday > 0)
                      _fit(l.todayPlus(chain.packedToday), 14, FontWeight.w500),
                    if (chain.packedOver > 0) ...[
                      const SizedBox(height: 4),
                      _OverPill(l.overBy(chain.packedOver)),
                    ],
                  ],
                ),
              ),
              _fit(l.pcsShort(inStore), 24, FontWeight.w800),
            ],
          ),
        ),
      ),
    );
  }
}

class _BranchBadge extends ConsumerWidget {
  const _BranchBadge({required this.branch});
  final int branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Align(
    alignment: Alignment.centerLeft,
    child: Pill(
      branchName(context, branch, ref.watch(branchesProvider).value),
      icon: CupertinoIcons.building_2_fill,
    ),
  );
}

/// Admin: hammaning yozuvlari, xodimlar, modellar. Boshqaruvchi: o'z yozuvlari.
class _ManagerList extends ConsumerWidget {
  const _ManagerList({required this.admin});
  final bool admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final written = ref.watch(writtenTodayProvider).value;
    return GroupSection(
      children: [
        GroupRow(
          icon: CupertinoIcons.checkmark_alt_circle_fill,
          iconColor: AppColors.green,
          title: admin ? l.todayWorkVolume : l.todayWritten,
          subtitle: written == null || written.count == 0
              ? null
              : l.entriesSummary(written.count, written.total),
          onTap: () => context.push(Routes.todayEntries),
        ),
        GroupRow(
          icon: Icons.precision_manufacturing_outlined,
          iconColor: AppColors.indigo,
          title: l.allDepartments,
          onTap: () => context.push(Routes.work),
        ),
        GroupRow(
          icon: CupertinoIcons.person_2_fill,
          iconColor: AppColors.indigo,
          title: l.staff,
          onTap: () => context.push(Routes.staff),
        ),
        if (admin) ...[
          GroupRow(
            icon: Icons.checkroom,
            iconColor: AppColors.teal,
            title: l.models,
            onTap: () => context.go(Routes.models),
          ),
        ],
      ],
    );
  }
}

/// Boshliq: bugun nima bo'ldi — katta sonlar bilan.
class _BossToday extends ConsumerWidget {
  const _BossToday();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final days = ref.watch(allDepartmentDaysProvider);
    final sales = _salesToday(ref);
    final sold = sales.fold<int>(0, (a, s) => a + s.quantity);
    final revenue = sales.fold<Decimal>(
      Decimal.zero,
      (a, s) => a + (s.total ?? Decimal.zero),
    );
    return AsyncValueView(
      value: days,
      onRetry: () => ref.invalidate(allDepartmentDaysProvider),
      builder: (list) => GroupSection(
        title: l.today,
        children: [
          for (final (kind, d) in _stagesOf(list))
            GroupRow(
              icon: _stageStyle(kind).$1,
              iconColor: _stageStyle(kind).$2,
              title: context.tr(d.department.displayName),
              value: l.pcsShort(d.total),
              onTap: () => context.push(_stageRoutes[kind]!),
            ),
          _otherRow(context, list),
          GroupRow(
            icon: CupertinoIcons.bag_fill,
            iconColor: AppColors.pink,
            title: l.sold,
            subtitle: revenue > Decimal.zero
                ? l.revenue(fmtNum(revenue))
                : null,
            value: l.pcsShort(sold),
            onTap: () => context.go(Routes.sales),
          ),
        ],
      ),
    );
  }
}

/// Boshliq: har filial ishchilari bugun nechta qildi (kim yozganidan qat'i nazar).
class _BranchSection extends ConsumerWidget {
  const _BranchSection();

  static const _colors = [
    AppColors.blue,
    AppColors.purple,
    AppColors.teal,
    AppColors.orange,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final branches = ref.watch(branchesProvider).value;
    if (branches == null || branches.length < 2) return const SizedBox.shrink();
    final api = ref.watch(apiModeProvider);
    // Bugungi son: serverda bo'lim filialiga, demo'da ishchi filialiga qarab.
    int today(int branch) {
      if (api) {
        return (ref.watch(allDepartmentDaysProvider).value ?? const [])
            .where((d) => d.department.branchId == branch)
            .fold<int>(0, (a, d) => a + d.total);
      }
      final branchOf = {
        for (final w in ref.watch(allWorkersProvider).value ?? const <Worker>[])
          w.id: w.branch,
      };
      return (ref.watch(writtenTodayProvider).value?.entries ?? const [])
          .where((e) => branchOf[e.workerId] == branch)
          .fold<int>(0, (a, e) => a + e.quantity);
    }

    final staff = ref.watch(staffProvider).value ?? const [];
    String? manager(int branch) {
      final m = staff
          .where(
            (s) =>
                s.role == Role.boshqaruvchi && s.active && s.branch == branch,
          )
          .map((s) => context.tr(s.fio));
      return m.isEmpty ? null : m.join(', ');
    }

    return GroupSection(
      title: l.byBranches,
      children: [
        for (var i = 0; i < branches.length; i++)
          GroupRow(
            icon: CupertinoIcons.building_2_fill,
            iconColor: _colors[i % _colors.length],
            title: branchName(context, branches[i].id, branches),
            subtitle: manager(branches[i].id),
            value: l.pcsShort(today(branches[i].id)),
            onTap: () => context.push(Routes.todayEntries),
          ),
      ],
    );
  }
}

/// Joriy 15 kunlik davr: hisoblandi, to'landi, qoldiq.
class _SalarySection extends ConsumerWidget {
  const _SalarySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final periods = ref.watch(periodsProvider).value;
    if (periods == null || periods.isEmpty) return const SizedBox.shrink();
    final today = tashkentToday();
    final current = periods.firstWhere(
      (p) => !today.isBefore(p.start) && !today.isAfter(p.end),
      orElse: () => periods.last,
    );
    final report = ref.watch(salaryReportProvider(current.id)).value;
    void open() => context.go(Routes.salary);
    return GroupSection(
      title: '${l.salary} · ${rangeLabel(context, current.start, current.end)}',
      children: report == null
          ? [GroupRow(title: l.loading)]
          : [
              GroupRow(
                title: l.earned,
                value: somText(context, report.totalPayable),
                onTap: open,
              ),
              GroupRow(
                title: l.paidLabel,
                value: somText(context, report.totalPaid),
                valueColor: context.appPalette.success,
                onTap: open,
              ),
              GroupRow(
                title: l.balanceLabel,
                value: somText(context, report.totalPayable - report.totalPaid),
                onTap: open,
              ),
            ],
    );
  }
}

/// Boshqaruvchi: o'z ishchilarining shu 15 kunlik davrdagi ishi va oyligi
/// (oylik berishda qo'l ostida bo'lsin). Server ruxsat bermasa ko'rinmaydi.
class _BranchSalary extends ConsumerWidget {
  const _BranchSalary();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final periods = ref.watch(periodsProvider).value;
    final mine = ref.watch(branchStaffProvider).value;
    if (periods == null || periods.isEmpty || mine == null) {
      return const SizedBox.shrink();
    }
    final today = tashkentToday();
    final current = periods.firstWhere(
      (p) => !today.isBefore(p.start) && !today.isAfter(p.end),
      orElse: () => periods.first,
    );
    final report = ref.watch(salaryReportProvider(current.id)).value;
    if (report == null) return const SizedBox.shrink();
    final ids = {for (final m in mine) m.id};
    final rows =
        report.rows
            .where((r) => ids.contains(r.workerId) && r.pieces > 0)
            .toList()
          ..sort((a, b) => b.total.compareTo(a.total));
    if (rows.isEmpty) return const SizedBox.shrink();
    return GroupSection(
      title: '${l.salary} · ${rangeLabel(context, current.start, current.end)}',
      children: [
        for (final r in rows)
          // Narx hali qo'yilmagan bo'lsa "0 so'm" emas, faqat soni chiqadi.
          r.total.toDouble() > 0
              ? GroupRow(
                  title: context.tr(r.fio),
                  subtitle: l.pcs(r.pieces),
                  value: somText(context, r.total),
                )
              : GroupRow(title: context.tr(r.fio), value: l.pcs(r.pieces)),
      ],
    );
  }
}

class _BossLinks extends ConsumerWidget {
  const _BossLinks();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return GroupSection(
      children: [
        _fabricRow(context, ref),
        _expensesRow(context, ref),
        _ordersRow(context, ref),
        GroupRow(
          icon: CupertinoIcons.person_2_fill,
          iconColor: AppColors.indigo,
          title: l.staff,
          onTap: () => context.go(Routes.staff),
        ),
        GroupRow(
          icon: Icons.checkroom,
          iconColor: AppColors.teal,
          title: l.models,
          onTap: () => context.go(Routes.models),
        ),
        GroupRow(
          icon: CupertinoIcons.chart_bar_fill,
          iconColor: AppColors.purple,
          title: l.reports,
          onTap: () => context.go(Routes.reports),
        ),
        GroupRow(
          icon: CupertinoIcons.clock_fill,
          iconColor: AppColors.gray,
          title: l.auditLog,
          onTap: () => context.go(Routes.audit),
        ),
      ],
    );
  }
}

/// Sotuvchi: katta "Sotuv yozish", tayyor mahsulot qoldig'i, bugungi sotuv.
class _SellerSection extends ConsumerWidget {
  const _SellerSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider).value;
    final stock = ref.watch(stockProvider).value ?? const <StockRow>[];
    final grouped = <(int, int?), int>{};
    for (final s in stock) {
      grouped.update(
        (s.modelId, s.colorId),
        (v) => v + s.quantity,
        ifAbsent: () => s.quantity,
      );
    }
    final soldToday = _salesToday(ref).fold<int>(0, (a, s) => a + s.quantity);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BigGoldAction(
          title: l.newSale,
          icon: CupertinoIcons.bag_badge_plus,
          onTap: () => context.go(Routes.sale),
        ),
        const SizedBox(height: 22),
        GroupSection(
          title: l.readyStock,
          children: [
            if (grouped.isEmpty) GroupRow(title: l.stockEmpty),
            for (final MapEntry(key: (model, color), value: qty)
                in grouped.entries)
              GroupRow(
                title: catalog == null ? '' : context.tr(catalog.model(model)),
                subtitle: catalog == null || color == null
                    ? null
                    : context.tr(catalog.color(color)),
                value: l.pcsShort(qty),
              ),
          ],
        ),
        const SizedBox(height: 22),
        GroupSection(
          children: [
            GroupRow(
              icon: CupertinoIcons.calendar_today,
              iconColor: AppColors.red,
              title: l.todayGiven,
              value: l.pcsShort(soldToday),
              onTap: () => context.go(Routes.sales),
            ),
            GroupRow(
              icon: CupertinoIcons.person_3_fill,
              iconColor: AppColors.indigo,
              title: l.customers,
              onTap: () => context.push(Routes.customers),
            ),
            _ordersRow(context, ref),
            GroupRow(
              icon: CupertinoIcons.creditcard_fill,
              iconColor: AppColors.green,
              title: l.mySalary,
              onTap: () => context.go(Routes.mySalary),
            ),
          ],
        ),
      ],
    );
  }
}

class _TailorSection extends ConsumerWidget {
  const _TailorSection({required this.workerId});
  final int workerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final today = tashkentToday();
    final mine = ref.watch(myWorkProvider(workerId)).value ?? const [];
    final total = mine
        .where((e) => e.date == today)
        .fold<int>(0, (a, e) => a + e.quantity);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionCard(
          title: l.today,
          child: Text(
            l.pcs(total),
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w700,
              color: context.appPalette.text,
            ),
          ),
        ),
        const SizedBox(height: 22),
        GroupSection(
          children: [
            GroupRow(
              icon: CupertinoIcons.scissors,
              iconColor: AppColors.orange,
              title: l.myWork,
              onTap: () => context.go(Routes.myWork),
            ),
            GroupRow(
              icon: CupertinoIcons.creditcard_fill,
              iconColor: AppColors.green,
              title: l.mySalary,
              onTap: () => context.go(Routes.mySalary),
            ),
          ],
        ),
      ],
    );
  }
}
