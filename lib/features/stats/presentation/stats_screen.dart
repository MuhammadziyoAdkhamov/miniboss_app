import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/auth/role.dart';
import '../../../core/auth/session.dart';
import '../../../core/format/date.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dash_kit.dart';
import '../../../core/widgets/date_range.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../theme/tokens.dart';
import '../stats_strings.dart';
import 'overview_tab.dart';
import 'stats_view.dart';
import '../../../core/widgets/app_segmented.dart';

/// Bitta `/stats/*` so'rovi (record — qiymat bo'yicha teng, kesh kaliti).
typedef StatsArgs = ({String name, int? filialId, String? from, String? to});

final statsProvider = FutureProvider.autoDispose.family<dynamic, StatsArgs>((
  ref,
  a,
) {
  final isBoss = ref.watch(currentUserProvider)?.role == Role.boss;
  return ref
      .read(statsRepositoryProvider)
      .get(a.name, {'filial_id': ?a.filialId, 'from': ?a.from, 'to': ?a.to})
      .then((d) => a.name == 'profit' ? withRowMargins(d) : d)
      .then((d) => isBoss ? d : withoutBossOnly(d));
});

/// `/stats/profit` qatorlariga (model, filial, kun) foyda foizini qo'shadi:
/// server uni faqat jamida beradi. Formula o'sha: foyda × 100 / tushum.
Object? withRowMargins(Object? d) {
  if (d is! Map) return d;
  Object? rows(Object? v) => v is! List
      ? v
      : [
          for (final r in v)
            if (r is Map)
              {
                ...r,
                'margin_percent': _pct(r['profit_uzs'], r['revenue_uzs']),
                'markup_percent': _pct(r['profit_uzs'], r['cost_uzs']),
              }
            else
              r,
        ];
  return {
    for (final e in d.entries)
      e.key: e.key.toString().startsWith('by_')
          ? rows(e.value)
          : e.key == 'totals' && e.value is Map
          ? {
              ...(e.value as Map),
              'markup_percent': _pct(
                (e.value as Map)['profit_uzs'],
                (e.value as Map)['cost_uzs'],
              ),
            }
          : e.value,
  };
}

/// Foiz bir xonali kasr bilan; bo'luvchi 0 bo'lsa `null` ("—").
num? _pct(Object? part, Object? base) {
  final b = statNum(base) ?? 0;
  if (b == 0) return null;
  return ((statNum(part) ?? 0) * 1000 / b).round() / 10;
}

enum _Period { today, week, month, range }

/// Bir tabdagi bo'lim: endpoint nomi, sarlavha, sana filtri kerakmi.
class _Section {
  const _Section(this.name, {this.title, this.dated = true});

  final String name;
  final String? title;
  final bool dated;
}

class _TabDef {
  const _TabDef(this.label, this.sections);

  final String label;
  final List<_Section> sections;
}

const _tabs = [
  _TabDef(StatsStrings.tabOverview, [_Section('overview')]),
  _TabDef(StatsStrings.tabProfit, [
    _Section('profit', title: StatsStrings.tabProfit),
    _Section('batch-costs', title: StatsStrings.costs, dated: false),
  ]),
  _TabDef(StatsStrings.tabProduction, [_Section('production')]),
  _TabDef(StatsStrings.tabWorkers, [_Section('workers')]),
  _TabDef(StatsStrings.tabStock, [_Section('stock', dated: false)]),
  _TabDef(StatsStrings.tabSales, [_Section('sales')]),
  _TabDef(StatsStrings.tabFinance, [_Section('finance')]),
];

/// Statistika (Boshliq va managerlar): davr + filial + tablar. "Foyda" va
/// "Sotuv" tablari faqat Boshliqda.
class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  _Period _period = _Period.today;
  DateTimeRange? _range;

  DateTimeRange get _dates {
    final t = today();
    return switch (_period) {
      _Period.today => DateTimeRange(start: t, end: t),
      _Period.week => DateTimeRange(
        start: t.subtract(Duration(days: t.weekday - 1)),
        end: t,
      ),
      _Period.month => DateTimeRange(start: DateTime(t.year, t.month), end: t),
      _Period.range => _range ?? DateTimeRange(start: t, end: t),
    };
  }

  Future<void> _pickRange() async {
    final picked = await pickDayOrRange(context, _range);
    if (picked == null || !mounted) return;
    setState(() {
      _range = picked;
      _period = _Period.range;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final dates = _dates;
    final filialId = ref.watch(selectedFilialProvider);
    final isBoss = ref.watch(currentUserProvider)?.role == Role.boss;
    final tabs = [
      for (final t in _tabs)
        if (isBoss ||
            (t.label != StatsStrings.tabProfit &&
                t.label != StatsStrings.tabSales))
          t,
    ];
    final rangeLabel = _range == null
        ? StatsStrings.range
        : rangeText(_range!, short: true);
    return DefaultTabController(
      length: tabs.length,
      child: SectionScaffold(
        section: AppSection.stats,
        title: l.sectionStats,
        bottom: TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [for (final t in tabs) Tab(text: t.label)],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                AppSpace.sm,
                AppSpace.lg,
                AppSpace.xs,
              ),
              child: SizedBox(
                width: double.infinity,
                child: AppSegmented<_Period>(
                  groupValue: _period,
                  padding: const EdgeInsets.all(3),
                  onValueChanged: (p) {
                    if (p == null) return;
                    if (p == _Period.range) {
                      _pickRange();
                    } else {
                      setState(() => _period = p);
                    }
                  },
                  children: {
                    for (final p in _Period.values)
                      p: _reTap(
                        // Tanlangan bo'lakni tanlagich qayta bosishda sezmaydi:
                        // boshqa kun tanlash uchun o'zimiz ushlaymiz.
                        p == _Period.range && _period == p ? _pickRange : null,
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            switch (p) {
                              _Period.today => StatsStrings.today,
                              _Period.week => StatsStrings.week,
                              _Period.month => StatsStrings.month,
                              _Period.range => rangeLabel,
                            },
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15),
                          ),
                        ),
                      ),
                  },
                ),
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  for (final t in tabs)
                    if (t.sections.first.name == 'overview')
                      OverviewTab(
                        filialId: filialId,
                        from: apiDate(dates.start),
                        to: apiDate(dates.end),
                      )
                    else
                      _StatsTab(
                        sections: t.sections,
                        filialId: filialId,
                        from: apiDate(dates.start),
                        to: apiDate(dates.end),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _reTap(VoidCallback? onTap, Widget child) => onTap == null
    ? child
    : GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: child,
      );

class _StatsTab extends ConsumerWidget {
  const _StatsTab({
    required this.sections,
    required this.filialId,
    required this.from,
    required this.to,
  });

  final List<_Section> sections;
  final int? filialId;
  final String from;
  final String to;

  StatsArgs _args(_Section s) => (
    name: s.name,
    filialId: filialId,
    from: s.dated ? from : null,
    to: s.dated ? to : null,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> refresh() async {
      for (final s in sections) {
        ref.invalidate(statsProvider(_args(s)));
      }
      await Future.wait([
        for (final s in sections)
          ref.read(statsProvider(_args(s)).future).catchError((_) => null),
      ]);
    }

    final single = sections.length == 1;
    if (single) {
      final args = _args(sections.first);
      final value = ref.watch(statsProvider(args));
      return RefreshIndicator(
        onRefresh: refresh,
        child: AsyncBody<dynamic>(
          value: value,
          onRetry: () => ref.invalidate(statsProvider(args)),
          isEmpty: isStatsEmpty,
          empty: _ScrollableFill(child: EmptyState(text: StatsStrings.empty)),
          data: (d) => _Scroll(children: [StatsView(data: d)]),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: _Scroll(
        children: [
          for (final s in sections) ...[
            if (s.title != null) DashHeader(s.title!),
            _SectionBody(args: _args(s)),
            const SizedBox(height: AppSpace.xl),
          ],
        ],
      ),
    );
  }
}

/// Ko'p bo'limli tabda bitta bo'lim (o'z yuklanish/xato holati bilan).
class _SectionBody extends ConsumerWidget {
  const _SectionBody({required this.args});

  final StatsArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(statsProvider(args));
    return AsyncBody<dynamic>(
      value: value,
      onRetry: () => ref.invalidate(statsProvider(args)),
      isEmpty: isStatsEmpty,
      empty: const Padding(
        padding: EdgeInsets.symmetric(vertical: AppSpace.lg),
        child: EmptyState(text: StatsStrings.empty),
      ),
      data: (d) => StatsView(data: d),
    );
  }
}

class _Scroll extends StatelessWidget {
  const _Scroll({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ListView(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(
      AppSpace.lg,
      AppSpace.sm,
      AppSpace.lg,
      96,
    ),
    children: children,
  );
}

class _ScrollableFill extends StatelessWidget {
  const _ScrollableFill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(height: c.maxHeight, child: child),
    ),
  );
}
