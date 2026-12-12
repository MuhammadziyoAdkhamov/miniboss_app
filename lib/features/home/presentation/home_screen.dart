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
import '../../moliya/data/finance_repository.dart';
import 'boss_overview.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../buyurtma/domain/order_models.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/stock_chain.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../../ombor/data/fabric_repository.dart';
import '../../ombor/domain/fabric_models.dart';
import '../../oylik/domain/salary_models.dart';
import '../../oylik/data/salary_repository.dart';
import '../../sotuv/data/sale_repository.dart';
import '../../sotuv/domain/sale_models.dart';
import '../../../core/theme/tokens.dart';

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
            _RejectedBanner(
              n,
              // Navbat sahifasi tikuvchiga yopiq (router _access).
              canOpen: user.role != Role.tikuvchi,
            ),
          ...switch (user.role) {
            Role.bos => const [BossOverview()],
            Role.admin => [
              const _ChainGrid(),
              // Admin ham asosiy boshqaruvchi kabi filiallar kesimini ko'radi.
              // Oylik serverda adminga yopiq (403) — tugmasiz.
              const _BossDashboard(salary: false),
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
              const _TodayKirimCard(),
              const _RecentKirim(),
              GroupSection(children: [_fabricRow(context, ref)]),
              AppButton(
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

/// Guruh ichidagi xato qatori: xabar va bosilsa qayta yuklash.
GroupRow _errorRow(BuildContext context, Object error, VoidCallback retry) =>
    GroupRow(
      icon: CupertinoIcons.exclamationmark_circle,
      iconColor: context.appPalette.danger,
      title: context.errorText(error),
      subtitle: context.l10n.retry,
      onTap: retry,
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

String _two(int n) => n.toString().padLeft(2, '0');

/// Omborchi: tepada sana-vaqt (avto), Kirish / Chiqish kartalari.
class _TodayKirimCard extends ConsumerWidget {
  const _TodayKirimCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Haftalik ro'yxat jadval bilan bir xil — bugungisi undan ajratiladi.
    final today = tashkentToday();
    final list = ref
        .watch(expensesProvider(ExpensePeriod.week))
        .value
        ?.where((e) => e.date == today)
        .toList();
    final active = list?.where((e) => !e.cancelled).length ?? 0;
    final p = context.appPalette;
    final n = tashkentNow();
    final l = context.l10n;
    Widget card(
      String title,
      String value,
      String sub,
      IconData icon,
      Color color,
      VoidCallback? onTap,
    ) => Expanded(
      child: Material(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
              AppSpace.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          fontSize: AppFont.body,
                          fontWeight: FontWeight.w600,
                          color: p.text,
                        ),
                      ),
                    ),
                    Icon(icon, color: color, size: 22),
                  ],
                ),
                const SizedBox(height: AppSpace.sm),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: AppFont.headlineLarge,
                      fontWeight: FontWeight.w800,
                      color: p.text,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.xxs),
                Text(
                  sub,
                  style: TextStyle(fontSize: AppFont.caption, color: p.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${shortDate(n)} · ${_two(n.hour)}:${_two(n.minute)} (${l.whAuto})',
          style: TextStyle(fontSize: AppFont.label, color: p.muted),
        ),
        const SizedBox(height: AppSpace.md),
        Row(
          children: [
            card(
              context.l10n.todayPurchasesTitle,
              list == null ? '—' : somText(context, expenseTotal(list)),
              context.l10n.purchasesCountToday(active),
              CupertinoIcons.cart,
              AppColors.blue,
              () => context.go(Routes.expenses),
            ),
          ],
        ),
      ],
    );
  }
}

/// Omborchi: daftardagidek jadval — Sana/Vaqt · Nomi · Izoh · Narxi.
class _RecentKirim extends ConsumerWidget {
  const _RecentKirim();

  static String _when(Expense e) {
    final d = e.stamp;
    final day = shortDate(d).substring(0, 5);
    final t = e.createdAt;
    return t == null ? day : '$day\n${_two(t.hour)}:${_two(t.minute)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(expensesProvider(ExpensePeriod.week));
    final p = context.appPalette;
    final list = [...?async.value]..sort((a, b) => b.stamp.compareTo(a.stamp));
    final head = TextStyle(fontSize: AppFont.caption, color: p.muted);
    final cell = TextStyle(fontSize: AppFont.label, color: p.text);
    Widget pad(Widget c) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.md,
      ),
      child: c,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.whInOut,
          style: TextStyle(
            fontSize: AppFont.title,
            fontWeight: FontWeight.w700,
            color: p.text,
          ),
        ),
        const SizedBox(height: AppSpace.md),
        Container(
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          clipBehavior: Clip.antiAlias,
          child: !async.hasValue
              ? (async.hasError
                    ? _errorRow(
                        context,
                        async.error!,
                        () => ref.invalidate(
                          expensesProvider(ExpensePeriod.week),
                        ),
                      )
                    : GroupRow(title: context.l10n.loading))
              : list.isEmpty
              ? GroupRow(title: context.l10n.whNoRows)
              : Table(
                  columnWidths: const {
                    0: IntrinsicColumnWidth(),
                    1: FlexColumnWidth(3),
                    2: FlexColumnWidth(2),
                    3: IntrinsicColumnWidth(),
                  },
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  border: TableBorder(
                    horizontalInside: BorderSide(
                      color: p.muted.withValues(alpha: .2),
                    ),
                  ),
                  children: [
                    TableRow(
                      children: [
                        pad(Text('Sana /\nVaqt', style: head)),
                        pad(Text(context.l10n.whColName, style: head)),
                        pad(Text(context.l10n.whColQty, style: head)),
                        pad(Text(context.l10n.whColPrice, style: head)),
                      ],
                    ),
                    for (final e in list.take(10))
                      TableRow(
                        children: [
                          pad(Text(_when(e), style: cell)),
                          pad(
                            Text(
                              e.name,
                              style: cell.copyWith(
                                decoration: e.cancelled
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                          pad(Text(e.qty ?? e.note ?? '', style: head)),
                          pad(
                            Text(
                              somText(context, e.amount),
                              style: cell.copyWith(
                                fontWeight: FontWeight.w600,
                                color: e.cancelled ? p.muted : AppColors.blue,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
        ),
      ],
    );
  }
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
    // Faol zakazlar soni — belgi burchagida qizil raqam.
    badge: active.length,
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

(IconData, Color) _chainStyle(ChainStep step) => switch (step) {
  ChainStep.cutting => (CupertinoIcons.scissors, AppColors.orange),
  ChainStep.averlok => (Icons.warehouse_rounded, AppColors.slate),
  ChainStep.sewing => (Icons.checkroom, AppColors.blue),
  ChainStep.raspa => (Icons.design_services_rounded, AppColors.pink),
  ChainStep.cleaning => (Icons.cleaning_services_rounded, AppColors.purple),
  ChainStep.ironing => (Icons.iron_rounded, AppColors.teal),
  ChainStep.packaging => (CupertinoIcons.cube_box_fill, AppColors.green),
};

/// Bo'lim kartasi bosilganda: hamma bo'lim uchun bitta ekran (ishchilar,
/// + model). Filialsiz (admin) va bir nechta filialda bo'lsa — filial so'raladi.
Future<void> _openDepartment(
  BuildContext context,
  WidgetRef ref,
  List<Department> group,
) async {
  if (group.isEmpty) return;
  var d = group.first;
  if (group.length > 1) {
    final branches = ref.read(branchesProvider).value;
    final picked = await showModalBottomSheet<Department>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(AppSpace.lg),
          children: [
            Text(
              ctx.l10n.branchLabel,
              style: const TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w700,
              ),
            ),
            for (final x in group)
              ListTile(
                title: Text(
                  x.branchId == null
                      ? ctx.tr(x.displayName)
                      : branchName(ctx, x.branchId!, branches),
                  style: const TextStyle(fontSize: AppFont.bodyLarge),
                ),
                onTap: () => Navigator.pop(ctx, x),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    d = picked;
  }
  if (context.mounted) context.push(Routes.stage(d.id));
}

/// Zanjirda bo'limi yo'q bosqichni tasdiq bilan qo'shadi (nomi bosqichniki).
Future<void> _addStep(
  BuildContext context,
  WidgetRef ref,
  ChainStep step,
) async {
  final l = context.l10n;
  final name = chainStepNames[step]!;
  if (!await confirmDialog(context, l.addDepartmentNamed(context.tr(name)))) {
    return;
  }
  if (!context.mounted) return;
  final branchId = await _departmentBranch(context, ref);
  if (branchId == null || !context.mounted) return;
  try {
    await ref
        .read(workRepositoryProvider)
        .createDepartment(
          name,
          isFinal: step == ChainStep.packaging,
          branchId: branchId,
        );
  } catch (e) {
    if (context.mounted) context.toastError(e);
  }
}

/// Bichuv, Averlok, Chok, Raspa, Chistka, Dazmol, Upakovka bo'limlarini tartib
/// bilan yaratadi (Upakovka — yakuniy: sotuv qoldig'i shundan).
Future<void> _createChain(BuildContext context, WidgetRef ref) async {
  if (!await confirmDialog(context, context.l10n.createChainAsk)) return;
  if (!context.mounted) return;
  final branchId = await _departmentBranch(context, ref);
  if (branchId == null || !context.mounted) return;
  final repo = ref.read(workRepositoryProvider);
  try {
    for (final step in ChainStep.values) {
      await repo.createDepartment(
        chainStepNames[step]!,
        isFinal: step == ChainStep.packaging,
        branchId: branchId,
      );
    }
  } catch (e) {
    if (context.mounted) context.toastError(e);
  }
}

Future<int?> _departmentBranch(BuildContext context, WidgetRef ref) async {
  final auth = ref.read(authProvider);
  if (auth is! AuthLoggedIn) return null;
  if (auth.user.role != Role.bos && auth.user.role != Role.admin) {
    return auth.user.branch;
  }
  try {
    final branches = await ref.read(branchesProvider.future);
    if (branches.isEmpty) return null;
    if (branches.length == 1) return branches.single.id;
    if (!context.mounted) return null;
    return await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.all(AppSpace.lg),
          children: [
            Text(
              ctx.l10n.branchLabel,
              style: const TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w700,
              ),
            ),
            for (final b in branches)
              ListTile(
                title: Text(branchName(ctx, b.id, branches)),
                onTap: () => Navigator.pop(ctx, b.id),
              ),
          ],
        ),
      ),
    );
  } catch (e) {
    if (context.mounted) context.toastError(e);
    return null;
  }
}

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
        // Bichuv → Averlok → Chok → Raspa → Chistka → Dazmol → Upakovka.
        // Bo'limi yo'qlari kulrang: bosilsa qo'shiladi.
        final byStep = {for (final s in chain.steps) s.step: s};
        final auth = ref.watch(authProvider);
        final branch = auth is AuthLoggedIn ? auth.user.branch : null;
        final packing = chain.packagingDepartment;
        // Filialdagi bo'limlar (admin — hammasi): karta bosilsa shu
        // bo'limning bitta ekrani ochiladi.
        final deps = [
          for (final d
              in ref.watch(departmentsProvider).value ?? const <Department>[])
            if (branch == null || d.branchId == branch) d,
        ];
        List<Department> depsOf(ChainStep step) => [
          for (final d in deps)
            if (chainStepOf(d) == step) d,
        ];
        // Zanjirdan tashqari bo'limlar (Averlok va h.k.): nomi bo'yicha guruh,
        // katta raqam — bugun bajarilgani.
        final extra = <String, List<Department>>{};
        for (final d in deps) {
          if (chainStepOf(d) == null) {
            extra.putIfAbsent(d.baseName, () => []).add(d);
          }
        }
        final entries = ref.watch(allEntriesProvider).value ?? const [];
        final today = tashkentToday();
        // Katta raqam — bosqichda hozir "Jarayonda" turgani (sanasidan qat'i
        // nazar); pastda — bugun "Qabul qilindi" bo'lgani.
        int busyNow(List<Department> group) {
          final ids = {for (final d in group) d.id};
          return setCount(
            entries.where((e) => ids.contains(e.departmentId) && e.inProgress),
          );
        }

        int doneToday(List<Department> group) {
          final ids = {for (final d in group) d.id};
          return setCount(
            entries.where(
              (e) =>
                  ids.contains(e.departmentId) &&
                  e.date == today &&
                  !e.inProgress,
            ),
          );
        }

        Widget stepTile(ChainStep step, StepBalance s) {
          final group = depsOf(step).isEmpty ? [s.department] : depsOf(step);
          final accepted = doneToday(group);
          return _ChainTile(
            icon: _chainStyle(step).$1,
            color: _chainStyle(step).$2,
            title: step == ChainStep.cutting
                ? l.cutStock
                : context.tr(s.department.baseName),
            value: l.pcsShort(busyNow(group)),
            caption: step == ChainStep.cutting
                ? l.cuttingNow
                : l.stageBusyCaption,
            today: l.acceptedTodayCaption(accepted),
            onTap: () => _openDepartment(context, ref, depsOf(step)),
          );
        }

        final tiles = <Widget>[
          for (final step in ChainStep.values) ...[
            if (byStep[step] case final s?)
              stepTile(step, s)
            else if (step == ChainStep.packaging && packing != null)
              // Upakovkada mol turmaydi (darhol tayyor omborga o'tadi): katta
              // raqam — bugun qadoqlangani.
              _ChainTile(
                icon: _chainStyle(step).$1,
                color: _chainStyle(step).$2,
                title: context.tr(packing.baseName),
                value: l.pcsShort(busyNow(depsOf(step))),
                caption: l.stageBusyCaption,
                today: l.acceptedTodayCaption(chain.packedToday),
                onTap: () => _openDepartment(context, ref, depsOf(step)),
              )
            else if (chain.missing.contains(step))
              _ChainTile(
                icon: _chainStyle(step).$1,
                color: AppColors.gray,
                title: step == ChainStep.cutting
                    ? l.cutStock
                    : context.tr(chainStepNames[step]!),
                value: '+',
                onTap: () => _addStep(context, ref, step),
              ),
            // Averlok va boshqa yordamchi bo'limlar — Bichuvdan keyin.
            if (step == ChainStep.cutting)
              for (final MapEntry(key: name, value: group) in extra.entries)
                _ChainTile(
                  icon: Icons.design_services_rounded,
                  color: AppColors.pink,
                  title: context.tr(name),
                  value: l.pcsShort(busyNow(group)),
                  caption: l.stageBusyCaption,
                  today: l.acceptedTodayCaption(doneToday(group)),
                  onTap: () => _openDepartment(context, ref, group),
                ),
          ],
        ];
        return Column(
          children: [
            // Filialda hali bitta bo'lim yo'q: zanjirni bir bosishda yaratish.
            if (chain.steps.isEmpty) ...[
              AppButton(
                label: l.createChain,
                icon: CupertinoIcons.add,
                onPressed: () => _createChain(context, ref),
              ),
              const SizedBox(height: AppSpace.md),
            ],
            TileGrid(
              phoneColumns: tiles.length <= 4 ? 2 : 3,
              fillLastRow: true,
              children: tiles,
            ),
            if (tiles.isNotEmpty) const SizedBox(height: AppSpace.md),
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
    this.caption,
    this.today,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String value;

  /// Katta raqam nima ekanini aytadi ("Chistkaga o'tmagan").
  final String? caption;
  final String? today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 150,
    child: Material(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.round),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.sm,
            vertical: AppSpace.md,
          ),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 30, color: Colors.white),
                  const SizedBox(height: AppSpace.sm),
                  _fit(title, 18, FontWeight.w600),
                  const SizedBox(height: AppSpace.xs),
                  _fit(value, 24, FontWeight.w800),
                  if (caption != null) _fit(caption!, 14, FontWeight.w500),
                  if (today != null) _fit(today!, 14, FontWeight.w700),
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
      inStore = stockSetCount(stock);
    } else {
      final sales = ref.watch(salesProvider).value ?? const <SaleRecord>[];
      final sold = saleSetCount(sales);
      inStore = (chain.packed - sold).clamp(0, chain.packed);
    }
    return Material(
      color: AppColors.navy,
      borderRadius: BorderRadius.circular(AppRadius.round),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // Sotuvga tayyor mol (Upakovkadan keyin): faqat ko'rsatkich.
        onTap: null,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.lg,
          ),
          child: Row(
            children: [
              const Icon(
                Icons.warehouse_rounded,
                size: 34,
                color: Colors.white,
              ),
              const SizedBox(width: AppSpace.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: _fit(l.readyStock, 20, FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: AppSpace.md),
                        _fit(l.pcsShort(inStore), 26, FontWeight.w800),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: _fit(l.readyForSaleCaption, 14, FontWeight.w500),
                    ),
                    if (chain.packedToday > 0)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: _fit(
                          l.todayPlus(chain.packedToday),
                          14,
                          FontWeight.w700,
                        ),
                      ),
                  ],
                ),
              ),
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

/// Admin va boshqaruvchi bir xil ishlaydi: yozuvlar, bo'limlar, xodimlar,
/// modellar, mato ombori, bozorlik. Admin hamma filialni, boshqaruvchi o'z
/// filialini ko'radi (server cheklaydi).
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
          icon: CupertinoIcons.exclamationmark_triangle_fill,
          iconColor: AppColors.red,
          title: l.defectsTitle,
          onTap: () => context.push(Routes.defects),
        ),
        GroupRow(
          icon: CupertinoIcons.person_2_fill,
          iconColor: AppColors.indigo,
          title: l.staff,
          onTap: () => context.push(Routes.staff),
        ),
        GroupRow(
          icon: CupertinoIcons.chart_bar_alt_fill,
          iconColor: AppColors.purple,
          title: l.analytics,
          onTap: () => context.push(Routes.analytics),
        ),
        GroupRow(
          icon: CupertinoIcons.clock_fill,
          iconColor: AppColors.green,
          title: l.history,
          subtitle: l.historySubtitle,
          onTap: () => context.push(Routes.history),
        ),
        GroupRow(
          icon: Icons.checkroom,
          iconColor: AppColors.teal,
          title: l.models,
          onTap: () => context.go(Routes.models),
        ),
        // Boshqaruvchida zakazlar pastki tabda turadi.
        if (admin) _ordersRow(context, ref),
        _fabricRow(context, ref),
        _expensesRow(context, ref),
      ],
    );
  }
}

typedef _BranchDepartmentTotal = ({
  Department department,
  int total,
  bool stale,
});

/// Filialning bugungi bo'lim hisoblari. Serverda bo'lim filiali
/// (`filial_id`) aniq — faqat shu filial bo'limlari olinadi (ishchida filial
/// kelmaydi, uni hisobga olib bo'lmaydi). Demo'da filial ishchida.
List<_BranchDepartmentTotal> _branchDepartmentTotals(
  int branchId,
  List<DepartmentDay> days, {
  required bool api,
  List<WorkEntry>? entries,
}) {
  final date = tashkentToday();
  final rows = <_BranchDepartmentTotal>[];
  for (final day in days) {
    if (api) {
      if (day.department.branchId != branchId) continue;
      rows.add((
        department: day.department,
        // Tarkib qo'shilmaydi, "Jarayonda" ish sanalmaydi.
        total: entries == null
            ? day.total
            : setCount(
                entries.where(
                  (e) =>
                      e.departmentId == day.department.id &&
                      e.date == date &&
                      !e.inProgress,
                ),
              ),
        stale: day.stale,
      ));
    } else {
      final total = day.workers
          .where((w) => w.worker.branch == branchId)
          .fold<int>(0, (sum, w) => sum + w.quantity);
      if (total > 0) {
        rows.add((department: day.department, total: total, stale: false));
      }
    }
  }
  return rows;
}

/// Bo'lim qatorlari uch bosqich bo'yicha (asosiy bo'lim boshida).
Map<StageKind, List<_BranchDepartmentTotal>> _rowsByStage(
  List<_BranchDepartmentTotal> rows,
) {
  final groups = departmentsByStage([for (final r in rows) r.department]);
  final byId = {for (final r in rows) r.department.id: r};
  return {
    for (final kind in StageKind.values)
      kind: [for (final d in groups[kind]!) byId[d.id]!],
  };
}

String _stageTitle(BuildContext context, StageKind kind) => switch (kind) {
  StageKind.cutting => context.l10n.stageBichuv,
  StageKind.sewing => context.l10n.stageTikuv,
  StageKind.packaging => context.l10n.stageUpakovka,
};

class _BossDashboard extends ConsumerWidget {
  const _BossDashboard({this.salary = true});

  /// Filial kartasida "Oylik" tugmasi (faqat bos).
  final bool salary;

  static const _colors = [
    AppColors.blue,
    AppColors.purple,
    AppColors.teal,
    AppColors.orange,
    AppColors.pink,
    AppColors.indigo,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final branches = ref.watch(branchesProvider);
    final days = ref.watch(allDepartmentDaysProvider);
    final api = ref.watch(apiModeProvider);
    final periods = salary
        ? ref.watch(periodsProvider).value ?? const <SalaryPeriod>[]
        : const <SalaryPeriod>[];
    final today = tashkentToday();
    // Oylik sahifasi bilan bir xil davr: bugun ichida bo'lgani, bo'lmasa
    // yopilmagan birinchisi, bo'lmasa oxirgisi.
    final currentPeriod =
        periods
            .where((p) => !today.isBefore(p.start) && !today.isAfter(p.end))
            .firstOrNull ??
        periods.where((p) => !p.closed).firstOrNull ??
        periods.firstOrNull;

    return AsyncValueView(
      value: branches,
      onRetry: () => ref.invalidate(branchesProvider),
      builder: (list) {
        if (list.isEmpty) return const EmptyState();
        return AsyncValueView(
          value: days,
          onRetry: () => ref.invalidate(allDepartmentDaysProvider),
          builder: (departmentDays) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.xs,
                  0,
                  AppSpace.xs,
                  AppSpace.md,
                ),
                child: Text(
                  l.byBranches,
                  style: TextStyle(
                    fontSize: AppFont.titleLarge,
                    fontWeight: FontWeight.w700,
                    color: context.appPalette.text,
                  ),
                ),
              ),
              LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth >= 600
                      ? (constraints.maxWidth - 12) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (var i = 0; i < list.length; i++)
                        SizedBox(
                          width: width,
                          child: _BranchDashboardCard(
                            branch: list[i],
                            branches: list,
                            color: _colors[i % _colors.length],
                            rows: _branchDepartmentTotals(
                              entries: ref.watch(allEntriesProvider).value,
                              list[i].id,
                              departmentDays,
                              api: api,
                            ),
                            salaryPeriod: currentPeriod,
                            salary: salary,
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _BranchDashboardCard extends StatelessWidget {
  const _BranchDashboardCard({
    required this.branch,
    required this.branches,
    required this.color,
    required this.rows,
    required this.salaryPeriod,
    required this.salary,
  });

  final Branch branch;
  final List<Branch> branches;
  final Color color;
  final List<_BranchDepartmentTotal> rows;
  final SalaryPeriod? salaryPeriod;
  final bool salary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final total = rows.fold<int>(0, (sum, row) => sum + row.total);
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: context.appPalette.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  branchName(context, branch.id, branches),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFont.title,
                    fontWeight: FontWeight.w700,
                    color: context.appPalette.text,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    l.pcsShort(total),
                    style: TextStyle(
                      fontSize: AppFont.headlineLarge,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                  Text(
                    l.branchTodayTotalCaption,
                    style: TextStyle(
                      fontSize: AppFont.caption,
                      color: context.appPalette.muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpace.lg),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    showDragHandle: true,
                    builder: (_) => _BranchReportSheet(
                      branch: branch,
                      branches: branches,
                      rows: rows,
                    ),
                  ),
                  icon: const Icon(CupertinoIcons.chart_bar),
                  label: Text(l.reports, maxLines: 1),
                ),
              ),
              if (salary) ...[
                const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      final period = salaryPeriod;
                      if (period == null) {
                        context.go(Routes.salary);
                        return;
                      }
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        builder: (_) => _BranchSalarySheet(
                          branch: branch,
                          branches: branches,
                          period: period,
                        ),
                      );
                    },
                    icon: const Icon(CupertinoIcons.creditcard),
                    label: Text(l.salary, maxLines: 1),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _BranchReportSheet extends StatelessWidget {
  const _BranchReportSheet({
    required this.branch,
    required this.branches,
    required this.rows,
  });

  final Branch branch;
  final List<Branch> branches;
  final List<_BranchDepartmentTotal> rows;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final byStage = _rowsByStage(rows);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.sm,
          AppSpace.xl,
          AppSpace.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              branchName(context, branch.id, branches),
              style: const TextStyle(
                fontSize: AppFont.titleLarge,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpace.xxs),
            Text(
              '${l.today} · ${l.homeDepartments}',
              style: TextStyle(
                fontSize: AppFont.label,
                color: context.appPalette.muted,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            if (rows.isEmpty)
              const EmptyState()
            else
              for (final kind in StageKind.values)
                if (byStage[kind]!.isNotEmpty)
                  GroupSection(
                    title: _stageTitle(context, kind),
                    children: [
                      for (final row in byStage[kind]!)
                        GroupRow(
                          title: context.tr(row.department.baseName),
                          value: row.stale ? '—' : l.pcsShort(row.total),
                          onTap: () {
                            final router = GoRouter.of(context);
                            Navigator.of(context).pop();
                            router.push(Routes.stage(row.department.id));
                          },
                        ),
                    ],
                  ),
          ],
        ),
      ),
    );
  }
}

class _BranchSalarySheet extends ConsumerWidget {
  const _BranchSalarySheet({
    required this.branch,
    required this.branches,
    required this.period,
  });

  final Branch branch;
  final List<Branch> branches;
  final SalaryPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final staff = ref.watch(staffProvider);
    final report = ref.watch(salaryReportProvider(period.id));
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.sm,
          AppSpace.xl,
          AppSpace.xl,
        ),
        child: AsyncValueView(
          value: staff,
          onRetry: () => ref.invalidate(staffProvider),
          builder: (members) => AsyncValueView(
            value: report,
            onRetry: () => ref.invalidate(salaryReportProvider(period.id)),
            builder: (data) {
              final ids = {
                for (final member in members)
                  if (member.branch == branch.id) member.id,
              };
              final rows = data.rows
                  .where((row) => ids.contains(row.workerId))
                  .toList();
              final earned = rows.fold<Decimal>(
                Decimal.zero,
                (sum, row) => sum + row.total,
              );
              final paid = rows.fold<Decimal>(
                Decimal.zero,
                (sum, row) => sum + row.paid,
              );
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${branchName(context, branch.id, branches)} · ${l.salary}',
                      style: const TextStyle(
                        fontSize: AppFont.titleLarge,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    Text(
                      rangeLabel(context, period.start, period.end),
                      style: TextStyle(color: context.appPalette.muted),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    GroupSection(
                      children: [
                        GroupRow(
                          title: l.earned,
                          value: somText(context, earned),
                        ),
                        GroupRow(
                          title: l.paidLabel,
                          value: somText(context, paid),
                        ),
                        GroupRow(
                          title: l.balanceLabel,
                          value: somText(context, earned - paid),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.lg),
                    if (rows.isEmpty)
                      const EmptyState()
                    else
                      GroupSection(
                        children: [
                          for (final row in rows)
                            GroupRow(
                              title: context.tr(row.fio),
                              subtitle: l.pcs(row.pieces),
                              value: somText(context, row.total),
                            ),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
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

/// Sotuvchi: katta "Sotuv yozish", tayyor mahsulot qoldig'i, bugungi sotuv.
class _SellerSection extends ConsumerWidget {
  const _SellerSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider).value;
    final stockAsync = ref.watch(stockProvider);
    final stock = stockAsync.value ?? const <StockRow>[];
    final grouped = <(int, int?), int>{};
    for (final s in stock) {
      grouped.update(
        (s.modelId, s.colorId),
        (v) => v + s.quantity,
        ifAbsent: () => s.quantity,
      );
    }
    final soldToday = saleSetCount(_salesToday(ref));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BigAction(
          title: l.newSale,
          icon: CupertinoIcons.bag_badge_plus,
          onTap: () => context.go(Routes.sale),
        ),
        const SizedBox(height: AppSpace.xl),
        GroupSection(
          title: l.readyStock,
          children: [
            if (!stockAsync.hasValue)
              stockAsync.hasError
                  ? _errorRow(
                      context,
                      stockAsync.error!,
                      () => ref.invalidate(stockProvider),
                    )
                  : GroupRow(title: l.loading)
            else if (grouped.isEmpty)
              GroupRow(title: l.stockEmpty),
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
        const SizedBox(height: AppSpace.xl),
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
              fontSize: AppFont.hero,
              fontWeight: FontWeight.w700,
              color: context.appPalette.text,
            ),
          ),
        ),
        const SizedBox(height: AppSpace.xl),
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
