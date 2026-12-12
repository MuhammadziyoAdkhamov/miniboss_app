import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/data/branch_repository.dart';
import '../../../core/data/catalog_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../buyurtma/domain/order_models.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../../ish_yozish/domain/stock_chain.dart';
import '../../moliya/data/cost_repository.dart';
import '../../moliya/data/finance_repository.dart';
import '../../moliya/data/profit_provider.dart';
import '../../oylik/data/salary_repository.dart';
import '../../sotuv/data/sale_repository.dart';
import '../../sotuv/domain/sale_models.dart';
import '../../../core/theme/tokens.dart';

/// Boshliqning asosiy oynasi: davr, filial tablari (Umumiy | 1 | 2 | 3),
/// aniq pul (foyda = tushum − sotilganlar tannarxi − xarajat), hozirgi
/// jarayon va diqqat talab qiladigan narsalar. Boshqa bo'limlar — ≡ menyuda.
/// Davr "Hisobotlar" bilan umumiy — ikkala joyda bir xil son.
class BossBranchNotifier extends Notifier<int> {
  @override
  int build() => 0; // 0 — umumiy
  void set(int v) => state = v;
}

final bossBranchProvider = NotifierProvider<BossBranchNotifier, int>(
  BossBranchNotifier.new,
);

class BossOverview extends ConsumerWidget {
  const BossOverview({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    final branch = ref.watch(bossBranchProvider);
    final l = context.l10n;
    final period = ref.watch(financePeriodProvider);
    // Bosh sahifada aniq kun tanlanmaydi: u faqat "Hisobotlar"da.
    final shown =
        period == FinancePeriod.specificDate || period == FinancePeriod.year
        ? FinancePeriod.today
        : period;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceGroup<FinancePeriod>(
          choices: [
            Choice(FinancePeriod.today, l.today),
            Choice(FinancePeriod.yesterday, l.yesterday),
            Choice(FinancePeriod.week, l.last7Days),
            Choice(FinancePeriod.month, l.thisMonth),
          ],
          value: shown,
          onChanged: ref.read(financePeriodProvider.notifier).set,
        ),
        if (branches.length > 1) ...[
          const SizedBox(height: AppSpace.md),
          ChoiceGroup<int>(
            choices: [
              Choice(0, l.overall),
              for (final b in branches)
                Choice(b.id, branchName(context, b.id, branches)),
            ],
            value: branches.any((b) => b.id == branch) ? branch : 0,
            onChanged: ref.read(bossBranchProvider.notifier).set,
          ),
        ],
        const SizedBox(height: AppSpace.lg),
        if (branch == 0 || branches.length < 2) ...[
          const _MoneyBlock(),
          const SizedBox(height: AppSpace.lg),
          const _Attention(),
          const _Process(branch: null),
          const SizedBox(height: AppSpace.xl),
          const _BranchTable(),
        ] else ...[
          _BranchMoney(branch: branch),
          const SizedBox(height: AppSpace.lg),
          _Process(branch: branch),
        ],
      ],
    );
  }
}

/// Davrdagi tugagan ish yozuvlari ("Jarayonda"siz).
FinanceRange _range(WidgetRef ref) => financeRange(
  ref.watch(financePeriodProvider),
  selectedDate: ref.watch(financeSelectedDateProvider),
);

class _MoneyBlock extends ConsumerWidget {
  const _MoneyBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final stock = ref.watch(stockProvider).value;
    final ready = stock == null ? null : stockSetCount(stock);
    final prev = ref.watch(previousSalesProvider).value;
    return AsyncValueView(
      value: ref.watch(financeProvider),
      onRetry: () => ref.invalidate(financeProvider),
      builder: (s) {
        final loss = s.profit < Decimal.zero;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Big(
              label: l.profit,
              value: somText(context, s.profit.round()),
              color: loss ? p.danger : p.success,
              hint: s.report == null ? l.profitHint : l.profitHintExact,
              onTap: () => context.push(Routes.finance),
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                Expanded(
                  child: _Small(
                    label: l.income,
                    value: somText(context, s.income),
                    note: prev == null
                        ? null
                        : percentChange(
                            s.income.toDouble(),
                            prev.income.toDouble(),
                          ),
                    color: p.success,
                    onTap: () => context.push(Routes.finance),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: _Small(
                    label: l.expense,
                    value: somText(context, s.expense.round()),
                    color: p.danger,
                    onTap: () => context.push(Routes.finance),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                Expanded(
                  child: _Small(
                    label: l.kpiSold,
                    value: l.pcsShort(s.salesPieces),
                    note: prev == null
                        ? null
                        : percentChange(s.salesPieces, prev.pieces),
                    color: AppColors.pink,
                    onTap: () => context.go(Routes.sales),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: _Small(
                    label: l.readyStock,
                    value: ready == null ? '—' : l.pcsShort(ready),
                    color: AppColors.indigo,
                    onTap: () => context.go(Routes.sales),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            _Small(
              label: l.cashFlow,
              value: somText(context, s.cashNet.round()),
              note: null,
              color: s.cashNet < Decimal.zero ? p.danger : AppColors.teal,
              onTap: () => context.push(Routes.finance),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xs,
                AppSpace.xs,
                AppSpace.xs,
                0,
              ),
              child: Text(
                l.cashFlowHint,
                style: TextStyle(fontSize: AppFont.caption, color: p.muted),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Bitta filial puli: shu filial sotuvlari, ularning tannarxi va xarajatlari.
class _BranchMoney extends ConsumerWidget {
  const _BranchMoney({required this.branch});
  final int branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    return AsyncValueView(
      value: ref.watch(profitReportProvider(branch)),
      onRetry: () => ref.invalidate(profitReportProvider(branch)),
      builder: (r) {
        if (r == null) return const EmptyState();
        final loss = r.profit < Decimal.zero;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Big(
              label: l.profit,
              value: somText(context, r.profit.round()),
              color: loss ? p.danger : p.success,
              hint: l.profitHintExact,
              onTap: () => context.push(Routes.finance),
            ),
            const SizedBox(height: AppSpace.md),
            Row(
              children: [
                Expanded(
                  child: _Small(
                    label: l.income,
                    value: somText(context, r.income.round()),
                    color: p.success,
                    onTap: () => context.go(Routes.sales),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: _Small(
                    label: l.expense,
                    value: somText(
                      context,
                      (r.costOfSales + r.expenses + r.defects).round(),
                    ),
                    color: p.danger,
                    onTap: () => context.go(Routes.expenses),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.md),
            GroupSection(
              children: [
                GroupRow(
                  title: l.costOfSales,
                  value: somText(context, r.costOfSales.round()),
                ),
                GroupRow(
                  title: l.expensesTitle,
                  value: somText(context, r.expenses.round()),
                  onTap: () => context.go(Routes.expenses),
                ),
                if (r.defects > Decimal.zero)
                  GroupRow(
                    title: l.defectsCost,
                    value: somText(context, r.defects.round()),
                  ),
                GroupRow(
                  title: l.kpiSold,
                  value: l.pcsShort(r.soldParts),
                  onTap: () => context.go(Routes.sales),
                ),
              ],
            ),
            if (r.uncostedSales > 0)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.xs,
                  AppSpace.sm,
                  AppSpace.xs,
                  0,
                ),
                child: Text(
                  l.uncostedWarn(r.uncostedSales),
                  style: TextStyle(fontSize: AppFont.caption, color: p.danger),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Hozirgi jarayon: har model bo'yicha har bosqichda "ishda" (Jarayonda,
/// sanasidan qat'i nazar) va tanlangan davrda "tayyor" (qabul qilingan).
/// Bichuvda "Bichilyapti". Real vaqtda yangilanadi.
class _Process extends ConsumerWidget {
  const _Process({required this.branch});
  final int? branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final range = _range(ref);
    final depts = ref.watch(departmentsProvider).value ?? const <Department>[];
    final catalog = ref.watch(catalogProvider).value;
    final q = (branch: branch, from: range.from, to: range.to);
    return AsyncValueView(
      value: ref.watch(processProvider(q)),
      onRetry: () => ref.invalidate(processProvider(q)),
      builder: (all) {
        final byId = {
          for (final d in depts)
            if (branch == null || d.branchId == branch) d.id: d,
        };
        int order(Department d) => chainStepOf(d)?.index ?? 99;
        // model → bosqich nomi → (ishda, tayyor, tartib). Server komplekt
        // hisobida beradi; filiallardagi bir xil bosqich qo'shiladi.
        final rows = <int, Map<String, (int, int, int)>>{};
        for (final e in all) {
          final d = byId[e.departmentId];
          if (d == null) continue;
          final m = rows.putIfAbsent(e.modelId, () => {});
          final prev = m[d.baseName] ?? (0, 0, order(d));
          m[d.baseName] = (prev.$1 + e.busy, prev.$2 + e.done, prev.$3);
        }
        final models = rows.keys.toList()
          ..sort(
            (a, b) => (catalog?.model(a) ?? '$a').compareTo(
              catalog?.model(b) ?? '$b',
            ),
          );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xs,
                0,
                AppSpace.xs,
                AppSpace.sm,
              ),
              child: Text(
                l.processTitle,
                style: TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w800,
                  color: p.text,
                ),
              ),
            ),
            if (models.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.xs,
                  0,
                  AppSpace.xs,
                  AppSpace.sm,
                ),
                child: Text(
                  l.processEmpty,
                  style: TextStyle(fontSize: AppFont.label, color: p.muted),
                ),
              )
            else
              for (final m in models) ...[
                _ProcessCard(
                  title: catalog?.model(m) ?? '$m',
                  stages: rows[m]!.entries.toList()
                    ..sort((a, b) => a.value.$3.compareTo(b.value.$3)),
                ),
                const SizedBox(height: AppSpace.sm),
              ],
          ],
        );
      },
    );
  }
}

class _ProcessCard extends StatelessWidget {
  const _ProcessCard({required this.title, required this.stages});
  final String title;
  final List<MapEntry<String, (int, int, int)>> stages;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.lg,
        AppSpace.md,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: AppFont.title,
              fontWeight: FontWeight.w800,
              color: p.text,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              for (final MapEntry(key: name, value: (busy, done, order))
                  in stages)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: AppSpace.sm,
                  ),
                  decoration: BoxDecoration(
                    color: p.fill,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${context.tr(name)}  ',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        if (busy > 0)
                          TextSpan(
                            text: order == ChainStep.cutting.index
                                ? '${l.cuttingNow} $busy'
                                : l.processInWork(busy),
                            style: const TextStyle(color: AppColors.orange),
                          ),
                        if (busy > 0 && done > 0) const TextSpan(text: ' · '),
                        if (done > 0)
                          TextSpan(
                            text: l.processDone(done),
                            style: TextStyle(color: p.success),
                          ),
                      ],
                    ),
                    style: TextStyle(fontSize: AppFont.caption, color: p.text),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Katta karta: foyda.
class _Big extends StatelessWidget {
  const _Big({
    required this.label,
    required this.value,
    required this.color,
    required this.hint,
    required this.onTap,
  });
  final String label;
  final String value;
  final Color color;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color.withValues(alpha: 0.12),
    borderRadius: BorderRadius.circular(AppRadius.round),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          AppSpace.lg,
          AppSpace.xl,
          AppSpace.lg,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w700,
                color: context.appPalette.text,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: AppFont.display,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
            Text(
              hint,
              style: TextStyle(
                fontSize: AppFont.caption,
                color: context.appPalette.muted,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Kichik karta: tushum, chiqim, sotildi, tayyor.
class _Small extends StatelessWidget {
  const _Small({
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
    this.note,
  });
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  /// O'tgan davrga nisbatan ("+12%").
  final String? note;

  @override
  Widget build(BuildContext context) => Material(
    color: context.appPalette.surface,
    borderRadius: BorderRadius.circular(AppRadius.xl),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.md,
          AppSpace.lg,
          AppSpace.md,
        ),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: color, width: 5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFont.label,
                fontWeight: FontWeight.w600,
                color: context.appPalette.muted,
              ),
            ),
            const SizedBox(height: AppSpace.xxs),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: AppFont.headline,
                  fontWeight: FontWeight.w800,
                  color: context.appPalette.text,
                ),
              ),
            ),
            if (note != null)
              Text(
                context.l10n.vsPrevious(note!),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFont.caption,
                  fontWeight: FontWeight.w600,
                  color: note!.startsWith('+')
                      ? context.appPalette.success
                      : context.appPalette.danger,
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Diqqat: faqat bor narsalar chiqadi (bo'lmasa — umuman ko'rinmaydi).
class _Attention extends ConsumerWidget {
  const _Attention();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final today = tashkentToday();
    final s = ref.watch(financeProvider).value;
    final orders = ref.watch(ordersProvider).value ?? const <Order>[];
    final overdue = orders
        .where(
          (o) =>
              (o.status == OrderStatus.yangi ||
                  o.status == OrderStatus.jarayonda) &&
              o.isOverdue(today),
        )
        .length;
    final periods = ref.watch(periodsProvider).value ?? const [];
    final current = periods
        .where((p) => !today.isBefore(p.start) && !today.isAfter(p.end))
        .firstOrNull;
    final report = current == null
        ? null
        : ref.watch(salaryReportProvider(current.id)).value;
    final due = report == null
        ? Decimal.zero
        : report.totalPayable - report.totalPaid;

    final rows = <Widget>[
      if (overdue > 0)
        GroupRow(
          icon: CupertinoIcons.clock_fill,
          iconColor: AppColors.red,
          title: l.overdueOrders(overdue),
          onTap: () => context.go(Routes.orders),
        ),
      if (due > Decimal.zero && current != null)
        GroupRow(
          icon: CupertinoIcons.creditcard_fill,
          iconColor: AppColors.orange,
          title: l.salaryDue,
          subtitle: rangeLabel(context, current.start, current.end),
          value: somText(context, due),
          onTap: () => context.go(Routes.salary),
        ),
      if (s != null && s.unpricedSales > 0)
        GroupRow(
          icon: CupertinoIcons.tag_fill,
          iconColor: AppColors.orange,
          title: l.unpricedSalesWarn(s.unpricedSales),
          onTap: () => context.go(Routes.sales),
        ),
      if (s != null && s.debt > Decimal.zero)
        GroupRow(
          icon: CupertinoIcons.person_crop_circle_badge_exclam,
          iconColor: AppColors.red,
          title: l.debtNow,
          value: somText(context, s.debt),
          onTap: () => context.go(Routes.sales),
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: GroupSection(title: l.attention, children: rows),
    );
  }
}

/// Filiallar jadvali: har filial — bitta qator, ustunlar — Bichuv, Tikuv,
/// Upakovka (asosiy bo'limlar). Tarkib (kostyum+kofta) bitta sanaladi,
/// "Jarayonda" ish sanalmaydi. Qator bosilsa — filialning barcha bo'limlari.
class _BranchTable extends ConsumerWidget {
  const _BranchTable();

  static const _kinds = [
    StageKind.cutting,
    StageKind.sewing,
    StageKind.packaging,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final range = _range(ref);
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    final depts = ref.watch(departmentsProvider).value ?? const <Department>[];
    final q = (branch: null, from: range.from, to: range.to);
    return AsyncValueView(
      value: ref.watch(processProvider(q)),
      onRetry: () => ref.invalidate(processProvider(q)),
      builder: (all) {
        // Demo'da bo'limda filial yo'q — bitta qator.
        final split = depts.any((d) => d.branchId != null);
        final rows = <(String, int?, List<Department>)>[
          if (split)
            for (final b in branches)
              (
                branchName(context, b.id, branches),
                b.id,
                [
                  for (final d in depts)
                    if (d.branchId == b.id) d,
                ],
              )
          else
            (
              branches.isEmpty
                  ? l.homeDepartments
                  : branchName(context, branches.first.id, branches),
              null,
              depts,
            ),
        ];
        int count(Department d) => all
            .where((e) => e.departmentId == d.id)
            .fold(0, (a, e) => a + e.done);
        String title(StageKind k) => switch (k) {
          StageKind.cutting => l.stageBichuv,
          StageKind.sewing => l.stageTikuv,
          StageKind.packaging => l.stageUpakovka,
        };
        TextStyle head = TextStyle(
          fontSize: AppFont.caption,
          fontWeight: FontWeight.w700,
          color: p.muted,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xs,
                0,
                AppSpace.xs,
                AppSpace.sm,
              ),
              child: Text(
                l.productionByBranch,
                style: TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w800,
                  color: p.text,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(AppRadius.xl),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.lg,
                      AppSpace.md,
                      AppSpace.lg,
                      AppSpace.sm,
                    ),
                    child: Row(
                      children: [
                        Expanded(flex: 4, child: Text(l.branch, style: head)),
                        for (final k in _kinds)
                          Expanded(
                            flex: 3,
                            child: Text(
                              title(k),
                              textAlign: TextAlign.end,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: head,
                            ),
                          ),
                      ],
                    ),
                  ),
                  for (final (name, _, list) in rows) ...[
                    Divider(height: 1, color: p.fill),
                    InkWell(
                      onTap: () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        builder: (_) => _BranchSheet(
                          name: name,
                          rows: [
                            for (final d in list)
                              if (count(d) case final n when n > 0) (d, n),
                          ],
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpace.lg,
                          AppSpace.lg,
                          AppSpace.lg,
                          AppSpace.lg,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 4,
                              child: Text(
                                name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: AppFont.bodyLarge,
                                  fontWeight: FontWeight.w700,
                                  color: p.text,
                                ),
                              ),
                            ),
                            for (final k in _kinds)
                              Expanded(
                                flex: 3,
                                child: Text(
                                  switch (mainStages(list)[k]) {
                                    final d? => fmtNum(count(d)),
                                    null => '—',
                                  },
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    fontSize: AppFont.titleLarge,
                                    fontWeight: FontWeight.w800,
                                    color: p.text,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.xs,
                AppSpace.sm,
                AppSpace.xs,
                0,
              ),
              child: Text(
                '${l.branchTableHint}\n${l.tapBranchHint}',
                style: TextStyle(fontSize: AppFont.caption, color: p.muted),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _BranchSheet extends StatelessWidget {
  const _BranchSheet({required this.name, required this.rows});
  final String name;
  final List<(Department, int)> rows;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          0,
          AppSpace.xl,
          AppSpace.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              name,
              style: const TextStyle(
                fontSize: AppFont.titleLarge,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: AppSpace.md),
            if (rows.isEmpty)
              const EmptyState()
            else
              GroupSection(
                title: l.homeDepartments,
                children: [
                  for (final (d, n) in rows)
                    GroupRow(
                      title: context.tr(d.baseName),
                      value: l.pcsShort(n),
                      onTap: () {
                        Navigator.pop(context);
                        context.push(Routes.stage(d.id));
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
