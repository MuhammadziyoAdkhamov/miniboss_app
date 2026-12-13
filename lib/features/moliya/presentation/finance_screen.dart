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
import 'bar_chart.dart';
import 'finance_parts.dart';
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
            _DayPicker(
              day: selectedDate,
              onChanged: ref.read(financeSelectedDateProvider.notifier).set,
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

/// Aniq kun tanlash: ‹ oldingi kun · [sana] · keyingi kun ›.
/// Hamma tugma ≥48 px, sana tugmasi o'rtada keng.
class _DayPicker extends StatelessWidget {
  const _DayPicker({required this.day, required this.onChanged});
  final DateTime day;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final today = tashkentToday();
    final canBack = day.isAfter(DateTime(2000, 1, 1));
    final canForward = day.isBefore(today);
    Widget arrow(IconData icon, String tip, VoidCallback? onTap) => IconButton(
      tooltip: tip,
      onPressed: onTap,
      constraints: const BoxConstraints(minWidth: kMinTap, minHeight: kMinTap),
      color: p.accent,
      disabledColor: p.chevron,
      icon: Icon(icon, size: AppIcon.md),
    );
    return Row(
      children: [
        arrow(
          CupertinoIcons.chevron_left,
          l.previousDay,
          canBack
              ? () => onChanged(day.subtract(const Duration(days: 1)))
              : null,
        ),
        const SizedBox(width: AppSpace.xs),
        Expanded(
          child: SizedBox(
            width: double.infinity,
            child: AppButton(
              label: rangeLabel(context, day, day),
              icon: CupertinoIcons.calendar,
              kind: AppButtonKind.secondary,
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: day,
                  firstDate: DateTime(2000, 1, 1),
                  lastDate: today,
                );
                if (picked != null) onChanged(picked);
              },
            ),
          ),
        ),
        const SizedBox(width: AppSpace.xs),
        arrow(
          CupertinoIcons.chevron_right,
          l.nextDay,
          canForward ? () => onChanged(day.add(const Duration(days: 1))) : null,
        ),
      ],
    );
  }
}

/// Davrda hech narsa bo'lmasa: bitta aniq xabar (nol ustunlar o'rniga).
class _PeriodEmpty extends StatelessWidget {
  const _PeriodEmpty(this.message);
  final String message;

  @override
  Widget build(BuildContext context) => Material(
    color: context.appPalette.surface,
    borderRadius: BorderRadius.circular(AppRadius.md),
    child: EmptyState(icon: CupertinoIcons.chart_bar, message: message),
  );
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
    final profit = s.profitOrNull;
    final loss = profit != null && profit < Decimal.zero;
    // Davrda sotuv ham, chiqim ham bo'lmasa — nol ustunlar va nol qatorlar
    // o'rniga bitta aniq xabar. Biror qism kelmagan bo'lsa — bo'sh emas.
    final empty =
        s.missing.isEmpty &&
        s.salesPieces == 0 &&
        s.income == Decimal.zero &&
        s.expense == Decimal.zero &&
        s.fabricCost == Decimal.zero &&
        s.laborCost == Decimal.zero &&
        s.purchases == Decimal.zero &&
        s.entries.isEmpty &&
        s.topModels.isEmpty &&
        s.topCustomers.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Foydaga kerak qism kelmagan bo'lsa — "—" va nima kelmagani.
        _Hero(
          label: l.profit,
          hint: s.profitMissing.isEmpty
              ? l.profitHint
              : financeMissingText(context, s.profitMissing),
          value: profit,
          color: profit == null
              ? p.muted
              : loss
              ? p.danger
              : p.success,
        ),
        const SizedBox(height: AppSpace.md),
        Row(
          children: [
            Expanded(
              child: _Tile(
                label: l.income,
                value: s.incomeOrNull,
                color: p.success,
                note: switch (prev) {
                  final v? when s.incomeOrNull != null => percentChange(
                    s.income.toDouble(),
                    v.income.toDouble(),
                  ),
                  _ => null,
                },
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: _Tile(
                label: l.expense,
                value: s.expenseOrNull,
                color: p.danger,
              ),
            ),
          ],
        ),
        if (s.missing.isNotEmpty) ...[
          const SizedBox(height: AppSpace.md),
          _Warning(financeMissingText(context, s.missing)),
        ],
        if (s.unpricedSales > 0) ...[
          const SizedBox(height: AppSpace.md),
          _Warning(l.unpricedSalesWarn(s.unpricedSales)),
        ],
        const SizedBox(height: AppSpace.lg),
        if (empty) _PeriodEmpty(l.noMoneyPeriod),
        // Sotuv hisoboti kelmagan bo'lsa — "0 dona" va bo'sh ustunlar
        // o'rniga bu bo'lim ko'rsatilmaydi (ogohlantirish tepada).
        if (!empty && !s.lacks(FinancePart.sales)) ...[
          _Title(l.sales),
          SectionCard(
            title: [
              l.soldPieces(s.salesPieces),
              if (prev case final v?)
                if (percentChange(s.salesPieces, v.pieces) case final c?)
                  l.vsPrevious(c),
            ].join(' · '),
            child: _SalesBars(
              pieces: s.salesPieces,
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
        ],
        if (!empty) ...[
          _Title(l.expenseBreakdown),
          GroupSection(
            children: [
              GroupRow(
                title: l.fabricPurchase,
                value: s.lacks(FinancePart.fabric)
                    ? '—'
                    : somText(context, s.fabricCost),
              ),
              GroupRow(
                title: s.labor == null ? l.salaryPaid : l.laborCost,
                value: s.labor == null && s.lacks(FinancePart.salaryPayments)
                    ? '—'
                    : somText(context, s.laborCost),
              ),
              GroupRow(
                title: l.purchases,
                value: s.lacks(FinancePart.purchases)
                    ? '—'
                    : somText(context, s.purchases),
              ),
              GroupRow(
                title: l.expense,
                value: switch (s.expenseOrNull) {
                  final v? => somText(context, v),
                  null => '—',
                },
                valueColor: p.danger,
              ),
            ],
          ),
        ],
        // Qarz chiqim emas va davrga bog'liq emas — alohida.
        // Qarzlar kelmagan bo'lsa — qator "—" bilan (yo'qolib qolmaydi).
        if (s.lacks(FinancePart.debts) || s.debt > Decimal.zero) ...[
          const SizedBox(height: AppSpace.lg),
          GroupSection(
            children: [
              GroupRow(
                icon: CupertinoIcons.person_crop_circle_badge_exclam,
                iconColor: p.danger,
                title: l.debtNow,
                value: switch (s.debtOrNull) {
                  final v? => somText(context, v),
                  null => '—',
                },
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
            bottom: AppSpace.lg,
          ),
          child: Text(
            l.stageHint,
            style: TextStyle(fontSize: AppFont.caption, color: p.muted),
          ),
        ),
        if (groups.isEmpty && other.isEmpty) _PeriodEmpty(l.noEntriesPeriod),
        for (final (i, MapEntry(:key, :value)) in groups.entries.indexed) ...[
          if (i > 0) const SizedBox(height: AppSpace.lg),
          GroupSection(
            title: title(key),
            children: [
              for (final (name, pieces) in value)
                GroupRow(title: name, value: l.pcs(pieces)),
            ],
          ),
        ],
        if (other.isNotEmpty) ...[
          if (groups.isNotEmpty) const SizedBox(height: AppSpace.lg),
          GroupSection(
            children: [
              for (final (name, pieces) in other)
                GroupRow(title: name, value: l.pcs(pieces)),
            ],
          ),
        ],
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
                  // Faqat yozuvlar soni: dona hamma bosqichdan qo'shilgan
                  // bo'lardi.
                  value: l.entriesCount(w.entries),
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

  /// Null — hisoblab bo'lmadi ("—").
  final Decimal? value;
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
            fontSize: AppFont.bodyLarge,
            fontWeight: FontWeight.w600,
            color: context.appPalette.muted,
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value == null ? '—' : somText(context, value),
            maxLines: 1,
            style: TextStyle(
              fontSize: AppFont.hero,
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

  /// Null — hisoblab bo'lmadi ("—").
  final Decimal? value;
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
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: AppFont.body,
            fontWeight: FontWeight.w600,
            color: context.appPalette.muted,
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value == null ? '—' : somText(context, value),
            maxLines: 1,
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

class _SalesBars extends StatelessWidget {
  const _SalesBars({
    required this.pieces,
    required this.buckets,
    required this.color,
  });

  /// Davrdagi jami sotilgan dona (sarlavhadagi son).
  final int pieces;
  final List<_Bucket> buckets;
  final Color color;

  @override
  Widget build(BuildContext context) {
    // Davrda sotuv yo'q bo'lsa — bo'sh ustunlar emas, aniq matn.
    if (pieces == 0 && buckets.every((b) => b.value == 0)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
        child: Text(
          context.l10n.noData,
          style: TextStyle(
            fontSize: AppFont.body,
            color: context.appPalette.muted,
          ),
        ),
      );
    }
    return PeriodBars(
      labels: [for (final b in buckets) b.label],
      values: [for (final b in buckets) b.value],
      color: color,
    );
  }
}
