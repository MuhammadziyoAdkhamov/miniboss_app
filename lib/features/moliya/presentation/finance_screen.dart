import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/excel_button.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../data/finance_repository.dart';
import '../data/production_repository.dart';

/// Boshliq uchun asosiy tahlil ekrani: davr tanlanadi (bugun, kecha, hafta, oy,
/// yil), hammasi shu davr bo'yicha ko'rinadi.
class FinanceScreen extends ConsumerWidget {
  const FinanceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final period = ref.watch(financePeriodProvider);
    final range = financeRange(period);
    void refresh() {
      ref.invalidate(financeProvider);
      ref.invalidate(productionProvider);
    }

    return AppShell(
      title: l.reports,
      activePath: Routes.reports,
      child: PageList(
        onRefresh: refresh,
        children: [
          ChoiceGroup<FinancePeriod>(
            choices: [
              Choice(FinancePeriod.today, l.today),
              Choice(FinancePeriod.yesterday, l.yesterday),
              Choice(FinancePeriod.week, l.last7Days),
              Choice(FinancePeriod.month, l.thisMonth),
              Choice(FinancePeriod.year, l.thisYear),
            ],
            value: period,
            onChanged: ref.read(financePeriodProvider.notifier).set,
          ),
          AsyncValueView(
            value: ref.watch(financeProvider),
            onRetry: refresh,
            builder: (s) => _Money(s: s, yearly: period == FinancePeriod.year),
          ),
          AsyncValueView(
            value: ref.watch(productionProvider),
            onRetry: refresh,
            builder: (r) =>
                _Production(r: r, yearly: period == FinancePeriod.year),
          ),
          ExcelButton(
            path:
                '/hisobotlar/ishlab-chiqarish/excel?dan=${apiDate(range.from)}&gacha=${apiDate(range.to)}',
            fileName: 'ishlab_chiqarish.xlsx',
          ),
          ExcelButton(
            path:
                '/hisobotlar/sotuv/excel?dan=${apiDate(range.from)}&gacha=${apiDate(range.to)}',
            fileName: 'sotuv.xlsx',
          ),
          // Mato hisoboti
          ExcelButton(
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
  const _Money({required this.s, required this.yearly});
  final FinanceSummary s;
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
          value: s.profit,
          color: loss ? p.danger : p.success,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _Tile(label: l.income, value: s.income, color: p.success),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _Tile(label: l.expense, value: s.expense, color: p.danger),
            ),
          ],
        ),
        const SizedBox(height: 18),
        _Title(l.sales),
        SectionCard(
          title: l.pcs(s.salesPieces),
          child: _Bars(
            buckets: _bucketize({
              for (final d in s.salesDaily) d.date: d.pieces,
            }, yearly),
            color: p.accent,
          ),
        ),
        if (s.topCustomers.isNotEmpty) ...[
          const SizedBox(height: 14),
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
        const SizedBox(height: 18),
        _Title(l.expenseBreakdown),
        GroupSection(
          children: [
            GroupRow(
              title: l.fabricPurchase,
              value: somText(context, s.fabricCost),
            ),
            GroupRow(
              title: l.salaryPaid,
              value: somText(context, s.salaryPaid),
            ),
            GroupRow(title: l.purchases, value: somText(context, s.purchases)),
            GroupRow(
              title: l.customersDebt,
              value: somText(context, s.debt),
              valueColor: s.debt > Decimal.zero ? p.danger : null,
            ),
          ],
        ),
        if (s.entries.isNotEmpty) ...[
          const SizedBox(height: 18),
          _Title(l.ledger),
          GroupSection(
            children: [
              for (final e in s.entries.take(40))
                GroupRow(
                  title: context.tr(e.title),
                  subtitle: apiDate(e.date),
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

class _Production extends StatelessWidget {
  const _Production({required this.r, required this.yearly});
  final ProductionReport r;
  final bool yearly;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final maxPieces = r.departments.fold<int>(
      1,
      (a, d) => d.pieces > a ? d.pieces : a,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 18),
        _Title(l.production),
        SectionCard(
          title: l.pcs(r.pieces),
          child: Column(
            children: [
              _Bars(
                buckets: _bucketize(r.daily, yearly),
                color: AppColors.teal,
              ),
              if (r.departments.isNotEmpty) const SizedBox(height: 16),
              for (final d in r.departments)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              context.tr(d.name),
                              style: const TextStyle(fontSize: 17),
                            ),
                          ),
                          Text(
                            l.pcs(d.pieces),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: d.pieces / maxPieces,
                          minHeight: 10,
                          color: p.accent,
                          backgroundColor: p.fill,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        if (r.writers.isNotEmpty) ...[
          const SizedBox(height: 14),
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
          const SizedBox(height: 14),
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

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 8),
    child: Text(
      text,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
    ),
  );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.label, required this.value, required this.color});
  final String label;
  final Decimal value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: context.appPalette.muted,
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            somText(context, value),
            style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.label, required this.value, required this.color});
  final String label;
  final Decimal value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: context.appPalette.surface,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 16, color: context.appPalette.muted),
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            fmtNum(value),
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: color,
            ),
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

/// Yilda oyma-oy, boshqa davrlarda kunma-kun.
List<_Bucket> _bucketize(Map<DateTime, int> byDay, bool yearly) {
  final keys = byDay.keys.toList()..sort();
  if (!yearly) {
    return [for (final d in keys) _Bucket('${d.day}', byDay[d]!)];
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
                        heightFactor: (b.value / max).clamp(0.03, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (!many)
                      Text(
                        b.label,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 12,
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
