import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/branch_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/excel_button.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../data/finance_repository.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../data/production_repository.dart';
import '../../../core/theme/tokens.dart';

/// Bos uchun "Hisobotlar": davr yoki istalgan aniq kun tanlanadi.
class FinanceScreen extends ConsumerWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final period = ref.watch(financePeriodProvider);
    final selectedDate = ref.watch(financeSelectedDateProvider);
    final range = financeRange(period, selectedDate: selectedDate);
    void refresh() {
      ref.invalidate(financeProvider);
      ref.invalidate(productionProvider);
    }

    return AppShell(
      title: l.reports,
      activePath: Routes.finance,
      child: PageList(
        onRefresh: refresh,
        children: [
          ChoiceGroup<FinancePeriod>(
            choices: [
              Choice(FinancePeriod.today, l.today),
              Choice(FinancePeriod.yesterday, l.yesterday),
              Choice(FinancePeriod.specificDate, l.specificDate),
              Choice(FinancePeriod.week, l.last7Days),
              Choice(FinancePeriod.month, l.thisMonth),
              Choice(FinancePeriod.year, l.thisYear),
            ],
            value: period,
            onChanged: ref.read(financePeriodProvider.notifier).set,
          ),
          if (period == FinancePeriod.specificDate)
            Row(
              children: [
                IconButton(
                  tooltip: l.previousDay,
                  onPressed: selectedDate.isAfter(DateTime(2000, 1, 1))
                      ? () => ref
                            .read(financeSelectedDateProvider.notifier)
                            .set(selectedDate.subtract(const Duration(days: 1)))
                      : null,
                  icon: const Icon(CupertinoIcons.chevron_left),
                ),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final day = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2000, 1, 1),
                        lastDate: tashkentToday(),
                      );
                      if (day != null) {
                        ref.read(financeSelectedDateProvider.notifier).set(day);
                      }
                    },
                    icon: const Icon(CupertinoIcons.calendar),
                    label: Text(
                      rangeLabel(context, selectedDate, selectedDate),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l.nextDay,
                  onPressed: selectedDate.isBefore(tashkentToday())
                      ? () => ref
                            .read(financeSelectedDateProvider.notifier)
                            .set(selectedDate.add(const Duration(days: 1)))
                      : null,
                  icon: const Icon(CupertinoIcons.chevron_right),
                ),
              ],
            ),
          AsyncValueView(
            value: ref.watch(financeProvider),
            onRetry: refresh,
            builder: (s) => _Money(
              s: s,
              prev: ref.watch(previousSalesProvider).value,
              range: range,
              yearly: period == FinancePeriod.year,
            ),
          ),
          AsyncValueView(
            value: ref.watch(productionProvider),
            onRetry: refresh,
            builder: (r) => _Production(r: r),
          ),
          _Title(l.excelFiles),
          ExcelButton(
            label: l.excelProduction,
            path:
                '/hisobotlar/ishlab-chiqarish/excel?dan=${apiDate(range.from)}&gacha=${apiDate(range.to)}',
            fileName: 'ishlab_chiqarish.xlsx',
          ),
          ExcelButton(
            label: l.excelSales,
            path:
                '/hisobotlar/sotuv/excel?dan=${apiDate(range.from)}&gacha=${apiDate(range.to)}',
            fileName: 'sotuv.xlsx',
          ),
          ExcelButton(
            label: l.excelFabric,
            path:
                '/hisobotlar/mato/excel?dan=${apiDate(range.from)}&gacha=${apiDate(range.to)}',
            fileName: 'mato.xlsx',
          ),
        ],
      ),
    );
  }
}

class _Money extends StatelessWidget {
  const _Money({
    required this.s,
    required this.range,
    required this.yearly,
    this.prev,
  });
  final FinanceSummary s;

  /// Oldingi davr sotuvi — "+12%" uchun.
  final ({Decimal income, int pieces})? prev;
  final FinanceRange range;
  final bool yearly;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final loss = s.profit < Decimal.zero;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Hero(
          label: l.profit,
          hint: l.profitHint,
          value: s.profit,
          color: loss ? p.danger : p.success,
        ),
        const SizedBox(height: AppSpace.md),
        Row(
          children: [
            Expanded(
              child: _Tile(
                label: l.income,
                value: s.income,
                color: p.success,
                note: switch (prev) {
                  final v? => percentChange(
                    s.income.toDouble(),
                    v.income.toDouble(),
                  ),
                  null => null,
                },
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: _Tile(label: l.expense, value: s.expense, color: p.danger),
            ),
          ],
        ),
        if (s.unpricedSales > 0) ...[
          const SizedBox(height: AppSpace.md),
          _Warning(l.unpricedSalesWarn(s.unpricedSales)),
        ],
        const SizedBox(height: AppSpace.lg),
        _Title(l.sales),
        SectionCard(
          title: [
            l.soldPieces(s.salesPieces),
            if (prev case final v?)
              if (percentChange(s.salesPieces, v.pieces) case final c?)
                l.vsPrevious(c),
          ].join(' · '),
          child: _Bars(
            buckets: _bucketize(
              {for (final d in s.salesDaily) d.date: d.pieces},
              range,
              yearly,
            ),
            color: p.accent,
          ),
        ),
        if (s.topModels.isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          GroupSection(
            title: l.topModels,
            children: [
              for (final m in s.topModels.take(5))
                GroupRow(
                  title: context.tr(m.name),
                  subtitle: somText(context, m.sum),
                  value: l.pcs(m.pieces),
                ),
            ],
          ),
        ],
        if (s.topCustomers.isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          GroupSection(
            title: l.topCustomers,
            children: [
              for (final c in s.topCustomers.take(5))
                GroupRow(
                  title: context.tr(c.name),
                  subtitle: l.pcs(c.pieces),
                  value: somText(context, c.sum),
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpace.lg),
        _Title(l.expenseBreakdown),
        GroupSection(
          children: [
            GroupRow(
              title: l.fabricPurchase,
              value: somText(context, s.fabricCost),
            ),
            GroupRow(
              title: s.labor == null ? l.salaryPaid : l.laborCost,
              value: somText(context, s.laborCost),
            ),
            GroupRow(title: l.purchases, value: somText(context, s.purchases)),
            GroupRow(
              title: l.expense,
              value: somText(context, s.expense),
              valueColor: p.danger,
            ),
          ],
        ),
        // Qarz chiqim emas va davrga bog'liq emas — alohida.
        if (s.debt > Decimal.zero) ...[
          const SizedBox(height: AppSpace.lg),
          GroupSection(
            children: [
              GroupRow(
                icon: CupertinoIcons.person_crop_circle_badge_exclam,
                iconColor: p.danger,
                title: l.debtNow,
                value: somText(context, s.debt),
                valueColor: p.danger,
              ),
            ],
          ),
        ],
        if (s.entries.isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          _Title(l.ledger),
          GroupSection(
            children: [
              for (final e in s.entries.take(40))
                GroupRow(
                  title: switch (e.kind) {
                    FinanceKind.sale => l.ledgerSale(e.pieces ?? 0),
                    FinanceKind.salary => l.salaryPayment,
                    FinanceKind.fabric =>
                      '${l.fabricPurchase}: ${context.tr(e.title)}',
                    FinanceKind.purchase => context.tr(e.title),
                  },
                  subtitle: dayHeading(context, e.date),
                  value: '${e.income ? '+' : '−'}${fmtNum(e.amount)} ${l.som}',
                  valueColor: e.income ? p.success : p.danger,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Production extends ConsumerWidget {
  const _Production({required this.r});
  final ProductionReport r;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    // Raqamlar qo'shib yuborilmaydi: har filial alohida, bo'limlar zanjir
    // tartibida (Bichuv → Tikuv → … → Upakovka).
    final order = ref.watch(departmentsProvider).value ?? const <Department>[];
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    final byId = {for (final d in r.departments) d.id: d};
    final known = {for (final d in order) d.id};
    // Bosh sahifa bilan bir xil hisob: tarkib (kostyum+kofta) bitta,
    // "Jarayonda" ish sanalmaydi. Yozuvlar bo'lmasa — server soni.
    final range = financeRange(
      ref.watch(financePeriodProvider),
      selectedDate: ref.watch(financeSelectedDateProvider),
    );
    final all = ref.watch(allEntriesProvider).value;
    final done = all == null
        ? null
        : [
            for (final e in all)
              if (!e.inProgress &&
                  !e.date.isBefore(range.from) &&
                  !e.date.isAfter(range.to))
                e,
          ];
    int countOf(Department d) => done == null
        ? byId[d.id]?.pieces ?? 0
        : setCount(done.where((e) => e.departmentId == d.id));
    final groups = <int?, List<(String, int)>>{};
    for (final d in order) {
      final n = countOf(d);
      if (n == 0) continue;
      (groups[d.branchId] ??= []).add((context.tr(d.baseName), n));
    }
    final other = [
      for (final t in r.departments)
        if (!known.contains(t.id) && t.pieces > 0)
          (context.tr(t.name), t.pieces),
    ];
    final multi = groups.length > 1;
    String title(int? id) => id == null || !multi
        ? l.homeDepartments
        : branchName(context, id, branches);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpace.lg),
        _Title(l.production),
        Padding(
          padding: const EdgeInsets.only(
            left: AppSpace.xs,
            bottom: AppSpace.sm,
          ),
          child: Text(
            l.stageHint,
            style: TextStyle(fontSize: AppFont.caption, color: p.muted),
          ),
        ),
        if (groups.isEmpty && other.isEmpty)
          SectionCard(title: l.homeDepartments, child: Text(l.noData)),
        for (final MapEntry(:key, :value) in groups.entries)
          GroupSection(
            title: title(key),
            children: [
              for (final (name, pieces) in value)
                GroupRow(title: name, value: l.pcs(pieces)),
            ],
          ),
        if (other.isNotEmpty)
          GroupSection(
            children: [
              for (final (name, pieces) in other)
                GroupRow(title: name, value: l.pcs(pieces)),
            ],
          ),
        if (r.writers.isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          GroupSection(
            title: l.writtenByManagers,
            children: [
              for (final w in r.writers)
                GroupRow(
                  icon: CupertinoIcons.person_fill,
                  iconColor: AppColors.indigo,
                  title: context.tr(w.name),
                  subtitle: l.entriesCount(w.entries),
                  value: l.pcs(w.pieces),
                ),
            ],
          ),
        ],
        if (r.workers.isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          GroupSection(
            title: l.topWorkers,
            children: [
              for (final w in r.workers.take(7))
                GroupRow(
                  title: context.tr(w.name),
                  subtitle: w.sum == null ? null : somText(context, w.sum),
                  value: l.pcs(w.pieces),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Sariq ogohlantirish qatori (masalan, narxsiz sotuvlar).
class _Warning extends StatelessWidget {
  const _Warning(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpace.lg),
    decoration: BoxDecoration(
      color: AppColors.orange.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(AppRadius.lg),
    ),
    child: Row(
      children: [
        const Icon(
          CupertinoIcons.exclamationmark_triangle_fill,
          color: AppColors.orange,
        ),
        const SizedBox(width: AppSpace.md),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: AppFont.label,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: AppSpace.xs, bottom: AppSpace.sm),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: AppFont.titleLarge,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _Hero extends StatelessWidget {
  const _Hero({
    required this.label,
    required this.value,
    required this.color,
    this.hint,
  });
  final String label;
  final String? hint;
  final Decimal value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpace.xl),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppRadius.xl),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: AppFont.body,
            fontWeight: FontWeight.w600,
            color: context.appPalette.muted,
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            somText(context, value),
            style: TextStyle(
              fontSize: AppFont.display,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
        if (hint != null) ...[
          const SizedBox(height: AppSpace.xs),
          Text(
            hint!,
            style: TextStyle(
              fontSize: AppFont.caption,
              color: context.appPalette.muted,
            ),
          ),
        ],
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.value,
    required this.color,
    this.note,
  });
  final String label;
  final Decimal value;
  final Color color;

  /// O'tgan davrga nisbatan o'zgarish ("+12%").
  final String? note;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpace.lg),
    decoration: BoxDecoration(
      color: context.appPalette.surface,
      borderRadius: BorderRadius.circular(AppRadius.xl),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: AppFont.label,
            color: context.appPalette.muted,
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            somText(context, value),
            style: TextStyle(
              fontSize: AppFont.headline,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
        if (note != null)
          Text(
            context.l10n.vsPrevious(note!),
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
  );
}

class _Bucket {
  const _Bucket(this.label, this.value);
  final String label;
  final int value;
}

/// Yilda oyma-oy, boshqa davrlarda kunma-kun (sotuvsiz kun ham — 0 ustun,
/// aks holda ustunlar uzluksiz ko'rinib, chalg'itadi).
List<_Bucket> _bucketize(
  Map<DateTime, int> byDay,
  FinanceRange range,
  bool yearly,
) {
  final keys = byDay.keys.toList()..sort();
  if (!yearly) {
    return [
      for (
        var d = range.from;
        !d.isAfter(range.to);
        d = DateTime(d.year, d.month, d.day + 1)
      )
        _Bucket('${d.day}', byDay[d] ?? 0),
    ];
  }
  final months = <int, int>{};
  for (final d in keys) {
    months[d.month] = (months[d.month] ?? 0) + byDay[d]!;
  }
  return [
    for (final m in months.keys.toList()..sort()) _Bucket('$m', months[m]!),
  ];
}

class _Bars extends StatelessWidget {
  const _Bars({required this.buckets, required this.color});
  final List<_Bucket> buckets;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (buckets.isEmpty) return Text(context.l10n.noData);
    final max = buckets.fold<int>(1, (a, b) => b.value > a ? b.value : a);
    final many = buckets.length > 16;
    return SizedBox(
      height: 130,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final b in buckets)
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: many ? 1 : 3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Flexible(
                      child: FractionallySizedBox(
                        heightFactor: b.value == 0
                            ? 0.0
                            : (b.value / max).clamp(0.03, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(AppRadius.xs),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    if (!many)
                      Text(
                        b.label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: AppFont.caption,
                          color: context.appPalette.muted,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
