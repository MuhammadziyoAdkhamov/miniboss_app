import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/models/catalog.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/work_repository.dart';
import '../domain/work_models.dart';
import 'model_work_card.dart';
import '../../../core/theme/tokens.dart';

/// Ishchining tarixi: oy bo'yicha dashboard, modellar bo'yicha jami va
/// kunma-kun daftar (rang + son = jami × narx = summa). Oylik hisoblash uchun.
class WorkerHistoryScreen extends ConsumerStatefulWidget {
  const WorkerHistoryScreen({super.key, required this.workerId, this.fio});
  final int workerId;
  final String? fio;

  @override
  ConsumerState<WorkerHistoryScreen> createState() =>
      _WorkerHistoryScreenState();
}

class _WorkerHistoryScreenState extends ConsumerState<WorkerHistoryScreen> {
  late DateTime _month = DateTime(tashkentToday().year, tashkentToday().month);

  bool get _isCurrent {
    final t = tashkentToday();
    return _month.year == t.year && _month.month == t.month;
  }

  void _go(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final auth = ref.watch(authProvider);
    final showMoney = auth is AuthLoggedIn && auth.user.role.seesMoney;
    final range = (
      workerId: widget.workerId,
      from: _month,
      to: DateTime(_month.year, _month.month + 1, 0),
    );
    final entries = ref.watch(workerEntriesProvider(range));
    final catalog = ref.watch(catalogProvider);

    return AppShell(
      title: context.tr(widget.fio ?? l.history),
      activePath: Routes.work,
      child: AsyncValueView(
        value: catalog,
        onRetry: () => ref.invalidate(catalogProvider),
        builder: (c) => AsyncValueView(
          value: entries,
          onRetry: () => ref.invalidate(workerEntriesProvider(range)),
          builder: (list) => PageList(
            onRefresh: () => ref.invalidate(workerEntriesProvider(range)),
            spacing: AppSpace.xl,
            children: [
              _MonthBar(
                title: '${monthName(context, _month.month)} ${_month.year}',
                onPrev: () => _go(-1),
                onNext: _isCurrent ? null : () => _go(1),
              ),
              if (list.isEmpty)
                EmptyState(icon: CupertinoIcons.doc_text, message: l.noWorkYet)
              else ...[
                _Dashboard(entries: list, showMoney: showMoney),
                _ModelTotals(entries: list, catalog: c, showMoney: showMoney),
                ..._days(context, list, c, showMoney),
              ],
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _days(
    BuildContext context,
    List<WorkEntry> list,
    Catalog c,
    bool showMoney,
  ) {
    final byDay = <DateTime, List<WorkEntry>>{};
    for (final e in list) {
      byDay.putIfAbsent(e.date, () => []).add(e);
    }
    final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
    return [
      for (final d in days)
        _DayCard(day: d, entries: byDay[d]!, catalog: c, showMoney: showMoney),
    ];
  }
}

Decimal _sum(Iterable<WorkEntry> es) =>
    es.fold(Decimal.zero, (a, e) => a + (e.amount ?? Decimal.zero));

int _qty(Iterable<WorkEntry> es) => setCount(es);

/// Oy almashtirgich: ‹ oldingi oy | "Dekabr 2026" | keyingi oy ›.
/// O'qlar katta (≥48); joriy oydan keyinga o'tib bo'lmaydi.
class _MonthBar extends StatelessWidget {
  const _MonthBar({required this.title, required this.onPrev, this.onNext});
  final String title;
  final VoidCallback onPrev;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    Widget arrow(IconData icon, VoidCallback? onTap) => InkWell(
      onTap: onTap,
      child: SizedBox(
        width: kMinTap + AppSpace.sm,
        height: kMinTap + AppSpace.lg,
        child: Icon(
          icon,
          size: AppIcon.lg,
          color: onTap == null ? p.chevron : p.accent,
        ),
      ),
    );
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          arrow(CupertinoIcons.chevron_left, onPrev),
          Expanded(
            child: Text(
              // Oy nomi bosh harf bilan: "Dekabr 2026".
              title.isEmpty
                  ? title
                  : title[0].toUpperCase() + title.substring(1),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFont.titleLarge,
                fontWeight: FontWeight.w700,
                color: p.text,
              ),
            ),
          ),
          arrow(CupertinoIcons.chevron_right, onNext),
        ],
      ),
    );
  }
}

/// Oy bo'yicha katta sonlar: dona, ish kunlari, kuniga o'rtacha, summa.
/// Telefonda 2 ustun (toq bo'lsa oxirgisi to'liq kenglikda), keng ekranda
/// hammasi bir qatorda — kartalar tekis turadi.
class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.entries, required this.showMoney});
  final List<WorkEntry> entries;
  final bool showMoney;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final total = _qty(entries);
    final days = {for (final e in entries) e.date}.length;
    final sum = _sum(entries);
    final cards = [
      (l.pcsTotal, l.pcsShort(total)),
      (l.workDays, '$days'),
      (l.perDayAvg, l.pcsShort(days == 0 ? 0 : (total / days).round())),
      if (showMoney && sum > Decimal.zero) (l.sumTotal, somText(context, sum)),
    ];
    return LayoutBuilder(
      builder: (context, box) {
        final cols = box.maxWidth >= 600 ? cards.length : 2;
        // Pastga yaxlitlanadi: kasr qoldiq kartani yangi qatorga tushirmasin.
        final w = ((box.maxWidth - AppSpace.md * (cols - 1)) / cols)
            .floorToDouble();
        return Wrap(
          spacing: AppSpace.md,
          runSpacing: AppSpace.md,
          children: [
            for (final (i, (label, value)) in cards.indexed)
              Container(
                width: cols == 2 && i == cards.length - 1 && cards.length.isOdd
                    ? box.maxWidth
                    : w,
                padding: const EdgeInsets.all(AppSpace.lg),
                decoration: BoxDecoration(
                  color: p.surface,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: AppFont.label, color: p.muted),
                    ),
                    const SizedBox(height: AppSpace.xs),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: AppFont.headline,
                          fontWeight: FontWeight.w800,
                          color: p.text,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Modellar bo'yicha oy jami: model, dona, narx va summa.
class _ModelTotals extends StatelessWidget {
  const _ModelTotals({
    required this.entries,
    required this.catalog,
    required this.showMoney,
  });
  final List<WorkEntry> entries;
  final Catalog catalog;
  final bool showMoney;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final byModel = <int, List<WorkEntry>>{};
    for (final e in entries) {
      byModel.putIfAbsent(e.modelId, () => []).add(e);
    }
    return GroupSection(
      title: l.models,
      children: [
        for (final MapEntry(:key, :value) in byModel.entries)
          GroupRow(
            title: context.tr(catalog.model(key)),
            subtitle: showMoney ? _priceLine(context, value) : null,
            value: l.pcsShort(_qty(value)),
          ),
      ],
    );
  }
}

/// "× 5 000 = 120 000": narx bir xil bo'lsa; har xil bo'lsa faqat summa.
String? _priceLine(BuildContext context, List<WorkEntry> es) {
  final sum = _sum(es);
  if (sum <= Decimal.zero) return null;
  final prices = {for (final e in es) e.price ?? Decimal.zero};
  final qty = _qty(es);
  return prices.length == 1
      ? '$qty × ${fmtNum(prices.first)} = ${somText(context, sum)}'
      : somText(context, sum);
}

/// Bir kun: sarlavhada kun va jami, ichida model qatorlari daftardagidek:
/// "Kofta oq 10 + pushti 14 = 24 × 5 000 = 120 000".
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.day,
    required this.entries,
    required this.catalog,
    required this.showMoney,
  });
  final DateTime day;
  final List<WorkEntry> entries;
  final Catalog catalog;
  final bool showMoney;

  String _parts(BuildContext context, List<WorkEntry> es) {
    final merged = groupByModel(es, (_) => null, merge: true).first.items;
    return [
      for (final it in merged)
        [
          context.tr(
            catalog.type(
              it.typeId == null
                  ? 0
                  : partTypeId(catalog, it.typeId!, it.componentName),
            ),
          ),
          if (it.colorId != null) context.tr(catalog.color(it.colorId)),
          '${it.quantity}',
        ].where((x) => x.isNotEmpty).join(' '),
    ].join(' + ');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final sum = _sum(entries);
    final byModel = <int, List<WorkEntry>>{};
    for (final e in entries) {
      byModel.putIfAbsent(e.modelId, () => []).add(e);
    }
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
          // Jami qator kengligining ko'pi bilan yarmini oladi va kerak bo'lsa
          // kichrayadi: kun nomi ustuvor, ikkalasi ham sig'adi.
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                Expanded(
                  child: Text(
                    dayHeading(context, day),
                    style: TextStyle(
                      fontSize: AppFont.title,
                      fontWeight: FontWeight.w700,
                      color: context.appPalette.text,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                // Uzun summa katta shriftda ham sig'adi (kichrayadi).
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * 0.5),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      showMoney && sum > Decimal.zero
                          ? '${l.pcsShort(_qty(entries))} · ${somText(context, sum)}'
                          : l.pcsShort(_qty(entries)),
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: AppFont.bodyLarge,
                        fontWeight: FontWeight.w700,
                        color: context.appPalette.text,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        GroupSection(
          children: [
            for (final MapEntry(:key, :value) in byModel.entries)
              GroupRow(
                title: context.tr(catalog.model(key)),
                subtitle: [
                  _parts(context, value),
                  if (showMoney) ?_priceLine(context, value),
                ].join('\n'),
                value: l.pcsShort(_qty(value)),
              ),
          ],
        ),
      ],
    );
  }
}
