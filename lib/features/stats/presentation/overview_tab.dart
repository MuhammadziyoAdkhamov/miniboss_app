import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/dio_client.dart';
import '../../../core/auth/role.dart';
import '../../../core/auth/session.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dash_kit.dart';
import '../../../core/widgets/ios_kit.dart';
import '../../../data/repositories.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart';
import '../../../theme/tokens.dart';
import '../stats_strings.dart';
import 'drill_down.dart';
import 'explain.dart';

// ---------------------------------------------------------------------------
// JSON yordamchilari: `/stats/*` javoblari sxemasiz, shuning uchun hamma narsa
// ehtiyotkorlik bilan o'qiladi.

/// int / double / raqamli matnni songa aylantiradi, aks holda `null`.
num? statNum(Object? v) {
  if (v is num) return v;
  if (v is String) return num.tryParse(v.trim().replaceAll(' ', ''));
  return null;
}

/// Nomzod kalitlardan birinchi topilgan sonni qaytaradi: avval yuqori
/// darajada, keyin ichki obyektlarda (kenglik bo'yicha, 6 qavatgacha).
num? findStatNum(Object? data, List<String> keys) {
  var level = <Object?>[data];
  for (var depth = 0; depth < 6 && level.isNotEmpty; depth++) {
    final next = <Object?>[];
    for (final node in level) {
      if (node is! Map) continue;
      for (final k in keys) {
        final n = statNum(node[k]);
        if (n != null) return n;
      }
      next.addAll(node.values.whereType<Map<dynamic, dynamic>>());
    }
    level = next;
  }
  return null;
}

/// Ro'yxatni (yoki `items` / `rows` / `data` / `results` ichidagisini)
/// xaritalar ro'yxatiga aylantiradi.
List<Map<String, Object?>> statRows(Object? data) {
  Object? list = data;
  if (data is Map) {
    for (final k in const ['items', 'rows', 'data', 'results']) {
      final v = data[k];
      if (v is List) {
        list = v;
        break;
      }
    }
  }
  if (list is! List) return const [];
  return [
    for (final e in list)
      if (e is Map) e.map((k, v) => MapEntry(k.toString(), v)),
  ];
}

/// Qatorlar bo'yicha [key] qiymatlari yig'indisi.
num sumKey(Iterable<Map<String, Object?>> rows, String key) =>
    rows.fold<num>(0, (s, r) => s + (statNum(r[key]) ?? 0));

/// Oldingi, xuddi shu uzunlikdagi davr (`yyyy-MM-dd`).
({String from, String to}) previousRange(String from, String to) {
  DateTime day(String s) {
    final d = DateTime.parse(s);
    return DateTime.utc(d.year, d.month, d.day);
  }

  final start = day(from);
  final end = day(to);
  final days = end.difference(start).inDays + 1;
  final prevEnd = start.subtract(const Duration(days: 1));
  final prevStart = prevEnd.subtract(Duration(days: days - 1));
  return (from: apiDate(prevStart), to: apiDate(prevEnd));
}

// ---------------------------------------------------------------------------
// Ma'lumot.

/// `/stats/overview` dagi asosiy ko'rsatkichlar (yo'q bo'lsa 0).
class OverviewNumbers {
  const OverviewNumbers({
    required this.produced,
    required this.sold,
    required this.revenue,
    required this.raw,
    required this.expenses,
    required this.wages,
    required this.profit,
  });

  factory OverviewNumbers.parse(Object? d) {
    num f(List<String> keys) => findStatNum(d, keys) ?? 0;
    final revenue = f(const ['revenue_uzs', 'sales_uzs', 'sold_uzs']);
    final raw = f(const ['raw_purchase_uzs', 'raw_purchases_uzs', 'raw_uzs']);
    final expenses = f(const ['expenses_uzs', 'expense_uzs']);
    final wages = f(const ['wages_uzs', 'wage_uzs', 'salary_uzs']);
    return OverviewNumbers(
      produced: f(const ['produced_qty', 'production_qty', 'produced']),
      sold: f(const ['sold_qty', 'sales_qty', 'sold']),
      revenue: revenue,
      raw: raw,
      expenses: expenses,
      wages: wages,
      profit:
          findStatNum(d, const ['simple_profit_uzs', 'profit_uzs']) ??
          revenue - raw - expenses - wages,
    );
  }

  final num produced;
  final num sold;
  final num revenue;
  final num raw;
  final num expenses;
  final num wages;
  final num profit;
}

/// `/production/stages` dagi bitta bosqich.
class StageLoad {
  const StageLoad({
    required this.stage,
    required this.name,
    required this.waiting,
    required this.inProcess,
  });

  final Stage? stage;
  final String name;
  final num waiting;
  final num inProcess;

  num get queue => waiting + inProcess;
  String get title => stage?.title ?? name;
}

/// Ombordagi bitta qator (model · rang).
class StockLine {
  const StockLine(this.label, this.qty);

  final String label;
  final num qty;
}

/// Model bo'yicha ishlab chiqarilgan / sotilgan.
class ModelLine {
  const ModelLine(this.name, this.produced, this.sold);

  final String name;
  final num produced;
  final num sold;
}

/// "Umumiy" tab uchun yig'ilgan ma'lumot.
class OverviewData {
  const OverviewData({
    required this.current,
    required this.previous,
    required this.stages,
    required this.stock,
    required this.models,
    required this.loadedAt,
    this.netProfit,
    this.soldCost,
    this.daily = const [],
  });

  /// Sof foyda (`/stats/profit`): sotilgan narx − tannarx. Faqat Boshliqda;
  /// olinmasa `null`.
  final num? netProfit;

  /// Sotilgan mahsulot tannarxi (`/stats/profit` totals.cost_uzs).
  final num? soldCost;

  /// Kunlar bo'yicha: omborga tushgan (ishlab chiqarilgan) va sotilgan dona.
  final List<DayPoint> daily;

  final OverviewNumbers current;

  /// Oldingi davr (so'rov muvaffaqiyatsiz bo'lsa `null`).
  final OverviewNumbers? previous;

  /// `null` — so'rov muvaffaqiyatsiz.
  final List<StageLoad>? stages;
  final List<StockLine>? stock;
  final List<ModelLine> models;
  final DateTime loadedAt;

  /// Dona hisobidagi bo'limlar: Bichuvda dona emas, bichuvlar soni turadi,
  /// donaga qo'shilmaydi.
  Iterable<StageLoad>? get _pieces =>
      stages?.where((s) => s.stage != Stage.bichuv);

  num? get inProcess => _pieces?.fold<num>(0, (s, e) => s + e.inProcess);
  num? get waiting => _pieces?.fold<num>(0, (s, e) => s + e.waiting);
  num? get inStock => stock?.fold<num>(0, (s, e) => s + e.qty);
}

/// Bir kunlik nuqta: ishlab chiqarilgan va sotilgan dona.
typedef DayPoint = ({String day, num produced, num sold});

const _dayKeys = ['date', 'day', 'sana'];

/// JSON ichidan kun kalitli ro'yxatni topadi: {sana: son}.
Map<String, num> _byDay(Object? data, List<String> keys, [int depth = 0]) {
  if (depth > 5 || data == null) return const {};
  if (data is List) {
    final rows = statRows(data);
    String? dayOf(Map<String, Object?> r) {
      for (final k in _dayKeys) {
        final v = r[k]?.toString();
        if (v != null && v.length >= 10) return v.substring(0, 10);
      }
      return null;
    }

    if (rows.isNotEmpty && rows.every((r) => dayOf(r) != null)) {
      final out = <String, num>{};
      for (final r in rows) {
        final d = dayOf(r)!;
        out[d] = (out[d] ?? 0) + (_qtyOf(r, keys) ?? 0);
      }
      return out;
    }
    for (final e in data) {
      final f = _byDay(e, keys, depth + 1);
      if (f.isNotEmpty) return f;
    }
    return const {};
  }
  if (data is Map) {
    // Avval aniq nomli kalitlar.
    for (final k in const ['by_day', 'daily', 'days']) {
      final f = _byDay(data[k], keys, depth + 1);
      if (f.isNotEmpty) return f;
    }
    for (final v in data.values) {
      final f = _byDay(v, keys, depth + 1);
      if (f.isNotEmpty) return f;
    }
  }
  return const {};
}

List<DayPoint> _daily(Object? production, Object? sales) {
  final p = _byDay(production, _producedKeys);
  final s = _byDay(sales, _soldKeys);
  final days = {...p.keys, ...s.keys}.toList()..sort();
  return [for (final d in days) (day: d, produced: p[d] ?? 0, sold: s[d] ?? 0)];
}

List<StageLoad>? _parseStages(Object? d) {
  if (d == null) return null;
  final out = [
    for (final r in statRows(d))
      StageLoad(
        stage: Stage.tryParse(r['stage']?.toString()),
        name: (r['name'] ?? r['stage'] ?? '').toString(),
        waiting: statNum(r['waiting']) ?? 0,
        // "Ishlar"dagi kabi: hodimga berilgan + ishlayotgan = Jarayonda.
        inProcess: (statNum(r['given']) ?? 0) + (statNum(r['in_process']) ?? 0),
      ),
  ];
  out.sort((a, b) => (a.stage?.index ?? 99).compareTo(b.stage?.index ?? 99));
  return out;
}

List<StockLine>? _parseStock(Object? d) {
  if (d == null) return null;
  return [
    for (final r in statRows(d))
      StockLine(
        [
          (r['model_name'] ?? r['model_id'] ?? '—').toString(),
          if ((r['color']?.toString() ?? '').isNotEmpty) r['color'].toString(),
        ].join(' · '),
        statNum(r['qty']) ?? 0,
      ),
  ];
}

const _producedKeys = [
  'produced_qty',
  // `/stats/production`: by_model va by_day qatorlarida.
  'produced',
  'qty',
  'done_qty',
  'total_qty',
  'quantity',
  'count',
];
const _soldKeys = ['sold_qty', 'qty', 'total_qty', 'quantity', 'count'];

num? _qtyOf(Map<String, Object?> r, List<String> keys) {
  for (final k in keys) {
    final n = statNum(r[k]);
    if (n != null) return n;
  }
  return null;
}

/// JSON ichidan `model_name` va son kaliti bor ro'yxatni qidiradi.
List<Map<String, Object?>>? _findModelRows(
  Object? data,
  List<String> keys, [
  int depth = 0,
]) {
  if (depth > 5 || data == null) return null;
  if (data is List) {
    final rows = statRows(data);
    if (rows.any((r) => r['model_name'] != null && _qtyOf(r, keys) != null)) {
      return rows;
    }
    for (final e in data) {
      final f = _findModelRows(e, keys, depth + 1);
      if (f != null) return f;
    }
    return null;
  }
  if (data is Map) {
    for (final v in data.values) {
      final f = _findModelRows(v, keys, depth + 1);
      if (f != null) return f;
    }
  }
  return null;
}

List<ModelLine> _models(Object? production, Object? sales) {
  final produced = <String, num>{};
  final sold = <String, num>{};
  void add(Object? data, List<String> keys, Map<String, num> into) {
    for (final r
        in _findModelRows(data, keys) ?? const <Map<String, Object?>>[]) {
      final name = r['model_name']?.toString() ?? '';
      if (name.isEmpty) continue;
      into[name] = (into[name] ?? 0) + (_qtyOf(r, keys) ?? 0);
    }
  }

  add(production, _producedKeys, produced);
  add(sales, _soldKeys, sold);
  final names = {...produced.keys, ...sold.keys};
  final out = [
    for (final n in names) ModelLine(n, produced[n] ?? 0, sold[n] ?? 0),
  ];
  out.sort((a, b) => (b.produced + b.sold).compareTo(a.produced + a.sold));
  return out;
}

/// "Umumiy" tab so'rovi kaliti (record — qiymat bo'yicha teng).
typedef OverviewArgs = ({int? filialId, String from, String to});

/// Joriy va oldingi davr, bosqichlar, ombor va modellar — bitta yuklash.
final overviewProvider = FutureProvider.autoDispose
    .family<OverviewData, OverviewArgs>((ref, a) async {
      final stats = ref.read(statsRepositoryProvider);
      final api = ref.read(apiClientProvider);
      final prev = previousRange(a.from, a.to);
      // Sotuv va foyda faqat Boshliqqa: boshqalarga so'ralmaydi ham.
      final isBoss = ref.watch(currentUserProvider)?.role == Role.boss;
      final q = {'filial_id': ?a.filialId, 'from': a.from, 'to': a.to};
      final pq = {'filial_id': ?a.filialId, 'from': prev.from, 'to': prev.to};
      final fq = {'filial_id': ?a.filialId};

      Future<Object?> soft(Future<dynamic> f) async {
        try {
          return await f;
        } on Object catch (_) {
          return null;
        }
      }

      final r = await Future.wait<Object?>([
        stats.get('overview', q),
        soft(stats.get('overview', pq)),
        soft(api.get<dynamic>('/production/stages', query: fq)),
        soft(api.get<dynamic>('/stock', query: fq)),
        soft(stats.get('production', q)),
        if (isBoss) ...[
          soft(stats.get('sales', q)),
          soft(stats.get('profit', q)),
        ],
      ]);
      final sales = isBoss ? r[5] : null;
      final profit = isBoss ? r[6] : null;
      return OverviewData(
        current: OverviewNumbers.parse(r[0]),
        previous: r[1] == null ? null : OverviewNumbers.parse(r[1]),
        stages: _parseStages(r[2]),
        stock: _parseStock(r[3]),
        models: _models(r[4], sales),
        loadedAt: DateTime.now(),
        // `/stats/profit` → totals.profit_uzs (= tushum − tannarx); u
        // olinmasa `/stats/overview` → totals.net_profit_uzs (xuddi shu son).
        netProfit: !isBoss
            ? null
            : findStatNum(profit, const ['profit_uzs']) ??
                  findStatNum(r[0], const ['net_profit_uzs']),
        soldCost: !isBoss
            ? null
            : findStatNum(profit, const ['cost_uzs']) ??
                  findStatNum(r[0], const ['cost_of_goods_uzs']),
        daily: _daily(r[4], sales),
      );
    });

class _SaleRow {
  const _SaleRow({
    required this.date,
    required this.client,
    required this.qty,
    required this.totalUzs,
  });

  final String date;
  final String client;
  final num qty;
  final num totalUzs;
}

String _fmtDate(Object? v) {
  final s = v?.toString() ?? '';
  final d = DateTime.tryParse(s);
  return d == null ? s : formatDate(d);
}

final _salesDetailProvider = FutureProvider.autoDispose
    .family<List<_SaleRow>, OverviewArgs>((ref, a) async {
      final data = await ref
          .read(apiClientProvider)
          .get<dynamic>(
            '/sales',
            query: {
              'filial_id': ?a.filialId,
              'from': a.from,
              'to': a.to,
              'status': 'active',
              'limit': 200,
            },
          );
      return [
        for (final r in statRows(data))
          _SaleRow(
            date: _fmtDate(r['date']),
            client: (r['client_name'] ?? '—').toString(),
            qty: sumKey(statRows(r['items']), 'qty'),
            totalUzs: statNum(r['total_uzs']) ?? 0,
          ),
      ];
    });

// ---------------------------------------------------------------------------
// Ekran.

enum _Kpi { produced, sold, inProcess, inStock, raw, expenses, wages, profit }

String _kpiTitle(_Kpi k) => switch (k) {
  _Kpi.produced => StatsStrings.kpiProduced,
  _Kpi.sold => StatsStrings.kpiSold,
  _Kpi.inProcess => StatsStrings.kpiInProcess,
  _Kpi.inStock => StatsStrings.kpiInStock,
  _Kpi.raw => StatsStrings.kpiRaw,
  _Kpi.expenses => StatsStrings.kpiExpenses,
  _Kpi.wages => StatsStrings.kpiWages,
  _Kpi.profit => StatsStrings.kpiProfit,
};

String _qty(num n) => '${groupDigits(n.round())} ${StatsStrings.pcs}';
String _sum(num n) => formatSum(n.round());

/// "Umumiy" tab: ko'rsatkichlar, grafiklar va tafsilot oynasi. Sotuv,
/// xomashyo xaridi va foyda faqat Boshliqda.
class OverviewTab extends ConsumerWidget {
  const OverviewTab({
    super.key,
    required this.filialId,
    required this.from,
    required this.to,
  });

  final int? filialId;
  final String from;
  final String to;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final OverviewArgs args = (filialId: filialId, from: from, to: to);
    final value = ref.watch(overviewProvider(args));

    Future<void> refresh() async {
      ref.invalidate(overviewProvider(args));
      try {
        await ref.read(overviewProvider(args).future);
      } on Object catch (_) {
        // Xato holati ekranning o'zida ko'rsatiladi.
      }
    }

    final Widget child;
    if (value.isLoading) {
      child = const _OverviewSkeleton();
    } else if (value.hasError) {
      child = _Scroll(
        children: [
          const SizedBox(height: AppSpace.xxl),
          ErrorState(
            error: value.error ?? StatsStrings.loadFailed,
            onRetry: () => ref.invalidate(overviewProvider(args)),
          ),
        ],
      );
    } else if (value.value case final data?) {
      child = _OverviewContent(data: data, args: args);
    } else {
      child = const _OverviewSkeleton();
    }
    return RefreshIndicator(onRefresh: refresh, child: child);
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

class _OverviewContent extends ConsumerWidget {
  const _OverviewContent({required this.data, required this.args});

  final OverviewData data;
  final OverviewArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.appPalette;
    final c = data.current;
    final prev = data.previous;
    final isBoss = ref.watch(currentUserProvider)?.role == Role.boss;

    Widget? delta(num Function(OverviewNumbers n) pick, {required bool up}) {
      if (prev == null || pick(prev) == 0) return null;
      return _Delta(current: pick(c), previous: pick(prev), goodWhenUp: up);
    }

    final scope = (filialId: args.filialId, from: args.from, to: args.to);

    void openSheet(_Kpi k) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: p.surface,
      builder: (_) =>
          _DetailSheet(kpi: k, data: data, args: args, isBoss: isBoss),
    );

    /// Katta son bosilsa: qanday yig'ilgani pog'onama-pog'ona (Jami bilan).
    void open(_Kpi k) {
      final page = switch (k) {
        _Kpi.produced => producedDrill(scope, expected: c.produced),
        _Kpi.sold => salesDrill(scope, unit: DrillUnit.pcs, expected: c.sold),
        _Kpi.inStock => stockDrill(
          filialId: args.filialId,
          expected: data.inStock,
        ),
        _Kpi.raw => rawDrill(scope, expected: c.raw),
        _Kpi.expenses => expensesDrill(scope, expected: c.expenses),
        _Kpi.wages => wagesDrill(scope, expected: c.wages),
        _Kpi.profit => simpleProfitDrill(
          scope,
          revenue: c.revenue,
          raw: c.raw,
          expenses: c.expenses,
          wages: c.wages,
          expected: c.profit,
        ),
        _Kpi.inProcess => null,
      };
      if (page != null) {
        pushDrill(context, page);
        return;
      }
      openSheet(k);
    }

    final cards = [
      _KpiCard(
        title: StatsStrings.kpiProduced,
        value: c.produced,
        unit: StatsStrings.pcs,
        delta: delta((n) => n.produced, up: true),
        onTap: () => open(_Kpi.produced),
        info: producedInfo,
      ),
      if (isBoss)
        _KpiCard(
          title: StatsStrings.kpiSold,
          value: c.sold,
          unit: StatsStrings.pcs,
          secondary: _sum(c.revenue),
          delta: delta((n) => n.sold, up: true),
          onTap: () => open(_Kpi.sold),
          info: salesInfo(DrillUnit.pcs),
        ),
      _KpiCard(
        title: StatsStrings.kpiInProcess,
        value: data.inProcess,
        unit: StatsStrings.pcs,
        secondary: data.waiting == null
            ? null
            : '${StatsStrings.waiting}: ${groupDigits(data.waiting!.round())}',
        badge: StatsStrings.now,
        onTap: () => open(_Kpi.inProcess),
      ),
      _KpiCard(
        title: StatsStrings.kpiInStock,
        value: data.inStock,
        unit: StatsStrings.pcs,
        badge: StatsStrings.now,
        onTap: () => open(_Kpi.inStock),
        info: stockInfo,
      ),
      if (isBoss)
        _KpiCard(
          title: StatsStrings.kpiRaw,
          value: c.raw,
          unit: StatsStrings.sum,
          delta: delta((n) => n.raw, up: false),
          onTap: () => open(_Kpi.raw),
          info: rawInfo,
        ),
      _KpiCard(
        title: StatsStrings.kpiExpenses,
        value: c.expenses,
        unit: StatsStrings.sum,
        delta: delta((n) => n.expenses, up: false),
        onTap: () => open(_Kpi.expenses),
        info: expensesInfo,
      ),
      _KpiCard(
        title: StatsStrings.kpiWages,
        value: c.wages,
        unit: StatsStrings.sum,
        delta: delta((n) => n.wages, up: false),
        onTap: () => open(_Kpi.wages),
        info: wagesInfo,
      ),
      // Foyda faqat Boshliqqa.
      if (isBoss)
        _KpiCard(
          title: StatsStrings.kpiProfit,
          value: c.profit,
          unit: StatsStrings.sum,
          caption: StatsStrings.simpleProfitCaption,
          delta: delta((n) => n.profit, up: true),
          onTap: () => open(_Kpi.profit),
          info: simpleProfitInfo,
        ),
    ];

    final stages = data.stages;
    final t = data.loadedAt;
    final hhmm =
        '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}';
    final net = data.netProfit;
    return _Scroll(
      children: [
        if (isBoss && net != null) ...[
          HeroCard(
            onTap: () => pushDrill(context, profitDrill(scope, expected: net)),
            label: StatsStrings.netProfit,
            value: groupDigits(net.round()),
            unit: StatsStrings.sum,
            color: net < 0 ? AppColors.red : AppColors.deepBlue,
            chips: [
              HeroChip(
                '${StatsStrings.marginShort} ${pctText(net, c.revenue)}',
              ),
              if (data.soldCost != null)
                HeroChip(
                  '${StatsStrings.markupShort} ${pctText(net, data.soldCost!)}',
                ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          _ProfitBreakdown(
            revenue: c.revenue,
            cost: data.soldCost,
            profit: net,
          ),
          const SizedBox(height: AppSpace.md),
        ],
        _KpiGrid(cards: cards),
        if (data.daily.length >= 2) ...[
          const SizedBox(height: AppSpace.lg),
          SectionCard(
            title: StatsStrings.daily,
            child: _DailyChart(points: data.daily, showSold: isBoss),
          ),
        ],
        if (stages != null) ...[
          const SizedBox(height: AppSpace.lg),
          SectionCard(
            title: StatsStrings.stageMap,
            child: _StageMapChart(
              // Bichuv donada emas: bitta grafikda solishtirib bo'lmaydi.
              stages: [
                for (final s in stages)
                  if (s.stage != Stage.bichuv) s,
              ],
            ),
          ),
        ],
        const SizedBox(height: AppSpace.lg),
        SectionCard(
          title: StatsStrings.costStructure,
          child: _CostStructure(numbers: c, showRaw: isBoss),
        ),
        if (data.models.isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          SectionCard(
            title: StatsStrings.topModels,
            child: _TopModelsTable(
              models: data.models.take(5).toList(),
              showSold: isBoss,
            ),
          ),
        ],
        const SizedBox(height: AppSpace.lg),
        Center(
          child: Text(
            '${StatsStrings.updatedAt}: $hhmm',
            style: TextStyle(fontSize: AppFont.caption, color: p.muted),
          ),
        ),
      ],
    );
  }
}

/// Telefonda 2, keng ekranda (>= 600) 4 ustun; qatordagi kartalar bir xil
/// balandlikda.
class _KpiGrid extends StatelessWidget {
  const _KpiGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 600 ? 4 : 2;
        return Column(
          children: [
            for (var i = 0; i < cards.length; i += cols) ...[
              if (i > 0) const SizedBox(height: AppSpace.sm),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var j = i; j < i + cols; j++) ...[
                      if (j > i) const SizedBox(width: AppSpace.sm),
                      Expanded(
                        child: j < cards.length
                            ? cards[j]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.title,
    required this.value,
    required this.unit,
    this.secondary,
    this.caption,
    this.badge,
    this.delta,
    this.onTap,
    this.info,
  });

  final String title;

  /// Sarlavha yonidagi ⓘ: son nima va qanday hisoblandi.
  final Explain? info;

  /// `null` — manba yuklanmadi ("—").
  final num? value;
  final String unit;
  final String? secondary;
  final String? caption;
  final String? badge;
  final Widget? delta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final v = value;
    final badge = this.badge;
    final secondary = this.secondary;
    final caption = this.caption;
    final delta = this.delta;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpace.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFont.caption,
                    fontWeight: FontWeight.w600,
                    color: p.muted,
                  ),
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: AppSpace.xs),
                _Badge(badge),
              ],
              if (info != null) InfoIcon(info!, size: 18),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              v == null ? '—' : groupDigits(v.round()),
              maxLines: 1,
              style: TextStyle(
                fontSize: 30,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: v != null && v < 0 ? p.danger : p.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Text(
            unit,
            style: TextStyle(fontSize: AppFont.caption, color: p.muted),
          ),
          if (secondary != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.xs),
              // Son kesilmaydi: sig'masa biroz kichrayadi.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  secondary,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: AppFont.caption,
                    fontWeight: FontWeight.w600,
                    color: p.text,
                  ),
                ),
              ),
            ),
          if (caption != null)
            Text(
              caption,
              style: TextStyle(
                fontSize: AppFont.caption,
                fontStyle: FontStyle.italic,
                color: p.muted,
              ),
            ),
          const Spacer(),
          if (delta != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.sm),
              child: delta,
            ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.sm,
        vertical: AppSpace.xxs,
      ),
      decoration: BoxDecoration(
        color: p.accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: AppFont.caption,
          fontWeight: FontWeight.w700,
          color: p.accent,
        ),
      ),
    );
  }
}

/// Oldingi davrga nisbatan o'zgarish: "↑ 12%" / "↓ 5%".
class _Delta extends StatelessWidget {
  const _Delta({
    required this.current,
    required this.previous,
    required this.goodWhenUp,
  });

  final num current;
  final num previous;
  final bool goodWhenUp;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final pct = ((current - previous) / previous.abs() * 100).round();
    final up = pct > 0;
    final text = pct == 0 ? '0%' : '${up ? '↑' : '↓'} ${pct.abs()}%';
    final color = pct == 0
        ? p.muted
        : (up == goodWhenUp ? p.success : p.danger);
    return Semantics(
      label: '$text ${StatsStrings.vsPrevious}',
      excludeSemantics: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: AppFont.label,
          fontWeight: FontWeight.w700,
          color: context.inkOf(color),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Grafiklar.

/// Bosqichlar bo'yicha navbat (kutmoqda + jarayonda); eng kattasi ajratiladi,
/// bosilganda o'sha bosqich ishlari ochiladi.
class _StageMapChart extends StatelessWidget {
  const _StageMapChart({required this.stages});

  final List<StageLoad> stages;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    if (stages.isEmpty) {
      return Text(
        StatsStrings.noStages,
        style: TextStyle(fontSize: AppFont.body, color: p.muted),
      );
    }
    var maxIdx = -1;
    num maxV = 0;
    for (var i = 0; i < stages.length; i++) {
      if (stages[i].queue > maxV) {
        maxV = stages[i].queue;
        maxIdx = i;
      }
    }
    final top = maxV <= 0 ? 1.0 : maxV.toDouble() * 1.1;

    Widget label(double v, TitleMeta meta, {required bool value}) {
      final i = v.round();
      if (i < 0 || i >= stages.length || v != i.toDouble()) {
        return const SizedBox.shrink();
      }
      final s = stages[i];
      final st = s.stage;
      final Widget child;
      if (value) {
        child = Text(
          groupDigits(s.queue.round()),
          style: TextStyle(
            fontSize: AppFont.caption,
            fontWeight: i == maxIdx ? FontWeight.w800 : FontWeight.w600,
            color: i == maxIdx ? p.text : p.muted,
          ),
        );
      } else {
        child = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (st != null) ...[
              Icon(st.icon, size: 16, color: st.color),
              const SizedBox(width: AppSpace.xs),
            ],
            Text(
              s.title,
              style: TextStyle(
                fontSize: AppFont.caption,
                fontWeight: i == maxIdx ? FontWeight.w700 : FontWeight.w500,
                color: p.text,
              ),
            ),
          ],
        );
      }
      return SideTitleWidget(meta: meta, space: AppSpace.xs, child: child);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          StatsStrings.stageMapHint,
          style: TextStyle(fontSize: AppFont.caption, color: p.muted),
        ),
        const SizedBox(height: AppSpace.sm),
        SizedBox(
          height: stages.length * 40.0 + 8,
          child: BarChart(
            BarChartData(
              rotationQuarterTurns: 1,
              alignment: BarChartAlignment.spaceAround,
              minY: 0,
              maxY: top,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barTouchData: BarTouchData(
                handleBuiltInTouches: false,
                touchCallback: (event, response) {
                  if (event is! FlTapUpEvent) return;
                  final i = response?.spot?.touchedBarGroupIndex;
                  if (i == null || i < 0 || i >= stages.length) return;
                  final st = stages[i].stage;
                  if (st != null) context.go('/batches/stage/${st.api}');
                },
              ),
              titlesData: FlTitlesData(
                leftTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 112,
                    getTitlesWidget: (v, meta) => label(v, meta, value: false),
                  ),
                ),
                topTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 56,
                    getTitlesWidget: (v, meta) => label(v, meta, value: true),
                  ),
                ),
              ),
              barGroups: [
                for (var i = 0; i < stages.length; i++)
                  BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: stages[i].queue.toDouble(),
                        width: 20,
                        color: (stages[i].stage?.color ?? p.accent).withValues(
                          alpha: i == maxIdx ? 1 : 0.4,
                        ),
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: top,
                          color: p.fill,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Xomashyo, xarajatlar, ish haqi ranglari (halqa va ustunlarda bir xil).
const _costColors = [AppColors.orange, AppColors.teal, AppColors.purple];

/// Kunlar bo'yicha: omborga tushgan va (Boshliqda) sotilgan dona.
class _DailyChart extends StatelessWidget {
  const _DailyChart({required this.points, required this.showSold});

  final bool showSold;

  final List<DayPoint> points;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    num top = 0;
    for (final d in points) {
      top = math.max(top, math.max(d.produced, d.sold));
    }
    final maxY = top <= 0 ? 1.0 : top.toDouble() * 1.15;
    LineChartBarData line(num Function(DayPoint) pick, Color color) =>
        LineChartBarData(
          spots: [
            for (var i = 0; i < points.length; i++)
              FlSpot(i.toDouble(), pick(points[i]).toDouble()),
          ],
          isCurved: true,
          preventCurveOverShooting: true,
          color: color,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(show: points.length <= 10),
          belowBarData: BarAreaData(
            show: true,
            color: color.withValues(alpha: 0.10),
          ),
        );
    String dayLabel(int i) {
      final d = points[i].day;
      return d.length >= 10 ? '${int.parse(d.substring(8, 10))}' : d;
    }

    final step = math.max(1, (points.length / 6).ceil());
    Widget legend(Color c, String t) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: AppSpace.xs),
        Text(
          t,
          style: TextStyle(fontSize: AppFont.caption, color: p.text),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 180,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: maxY,
              gridData: FlGridData(
                drawVerticalLine: false,
                horizontalInterval: maxY / 4,
                getDrawingHorizontalLine: (_) =>
                    FlLine(color: p.fill, strokeWidth: 1),
              ),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 44,
                    interval: maxY / 4,
                    getTitlesWidget: (v, meta) => SideTitleWidget(
                      meta: meta,
                      child: Text(
                        groupDigits(v.round()),
                        style: TextStyle(fontSize: 11, color: p.muted),
                      ),
                    ),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: 1,
                    getTitlesWidget: (v, meta) {
                      final i = v.round();
                      if (v != i.toDouble() ||
                          i < 0 ||
                          i >= points.length ||
                          i % step != 0) {
                        return const SizedBox.shrink();
                      }
                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          dayLabel(i),
                          style: TextStyle(fontSize: 12, color: p.muted),
                        ),
                      );
                    },
                  ),
                ),
              ),
              lineBarsData: [
                line((d) => d.produced, AppColors.green),
                if (showSold) line((d) => d.sold, AppColors.blue),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpace.sm),
        Wrap(
          spacing: AppSpace.lg,
          children: [
            legend(AppColors.green, StatsStrings.dailyProduced),
            if (showSold) legend(AppColors.blue, StatsStrings.dailySold),
          ],
        ),
      ],
    );
  }
}

/// Xomashyo (faqat Boshliqda) / xarajatlar / ish haqi: so'm va ulush (%).
class _CostStructure extends StatelessWidget {
  const _CostStructure({required this.numbers, required this.showRaw});

  final bool showRaw;

  final OverviewNumbers numbers;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final items = [
      if (showRaw) (StatsStrings.kpiRaw, numbers.raw, _costColors[0]),
      (StatsStrings.kpiExpenses, numbers.expenses, _costColors[1]),
      (StatsStrings.kpiWages, numbers.wages, _costColors[2]),
    ];
    final total = items.fold<num>(0, (s, e) => s + math.max<num>(0, e.$2));
    final strong = TextStyle(
      fontSize: AppFont.body,
      fontWeight: FontWeight.w700,
      color: p.text,
    );
    return Column(
      children: [
        if (total > 0) ...[
          SizedBox(
            height: 160,
            child: PieChart(
              PieChartData(
                centerSpaceRadius: 46,
                sectionsSpace: 2,
                startDegreeOffset: -90,
                sections: [
                  for (var i = 0; i < items.length; i++)
                    if (items[i].$2 > 0)
                      PieChartSectionData(
                        value: items[i].$2.toDouble(),
                        color: items[i].$3,
                        radius: 26,
                        title: '${(items[i].$2 / total * 100).round()}%',
                        titleStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.lg),
        ],
        for (final (label, v, color) in items)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpace.md),
            child: _ShareBar(
              label: label,
              color: color,
              amount: v,
              share: total <= 0 ? 0 : math.max<num>(0, v) / total,
            ),
          ),
        Row(
          children: [
            Expanded(child: Text(StatsStrings.total, style: strong)),
            Text(_sum(total), style: strong),
          ],
        ),
      ],
    );
  }
}

class _ShareBar extends StatelessWidget {
  const _ShareBar({
    required this.label,
    required this.color,
    required this.amount,
    required this.share,
  });

  final String label;
  final Color color;
  final num amount;
  final num share;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: AppFont.body, color: p.text),
              ),
            ),
            Text(
              _sum(amount),
              style: TextStyle(
                fontSize: AppFont.body,
                fontWeight: FontWeight.w600,
                color: p.text,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.xs),
        Row(
          children: [
            Expanded(
              child: LinearProgressIndicator(
                value: share.clamp(0, 1).toDouble(),
                minHeight: 12,
                color: color,
                backgroundColor: p.fill,
                borderRadius: BorderRadius.circular(AppRadius.xs),
              ),
            ),
            SizedBox(
              width: 52,
              child: Text(
                '${(share * 100).round()}%',
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontSize: AppFont.caption,
                  fontWeight: FontWeight.w700,
                  color: p.muted,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TopModelsTable extends StatelessWidget {
  const _TopModelsTable({required this.models, required this.showSold});

  final bool showSold;

  final List<ModelLine> models;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final head = TextStyle(
      fontSize: AppFont.caption,
      fontWeight: FontWeight.w700,
      color: p.muted,
    );
    final cell = TextStyle(fontSize: AppFont.body, color: p.text);
    return Table(
      columnWidths: const {
        0: FlexColumnWidth(2),
        1: FlexColumnWidth(),
        2: FlexColumnWidth(),
      },
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        TableRow(
          children: [
            Text(StatsStrings.model, style: head),
            Text(
              StatsStrings.producedShort,
              textAlign: TextAlign.end,
              style: head,
            ),
            if (showSold)
              Text(
                StatsStrings.soldShort,
                textAlign: TextAlign.end,
                style: head,
              ),
          ],
        ),
        for (final m in models)
          TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
                child: Text(
                  m.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: cell,
                ),
              ),
              Text(
                groupDigits(m.produced.round()),
                textAlign: TextAlign.end,
                style: cell,
              ),
              if (showSold)
                Text(
                  groupDigits(m.sold.round()),
                  textAlign: TextAlign.end,
                  style: cell,
                ),
            ],
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Skelet (yuklanayotganda eski raqamlar ko'rsatilmaydi).

class _OverviewSkeleton extends StatelessWidget {
  const _OverviewSkeleton();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: StatsStrings.loading,
      child: _Scroll(
        children: [
          _KpiGrid(cards: [for (var i = 0; i < 8; i++) const _SkeletonCard()]),
          const SizedBox(height: AppSpace.lg),
          const _Bone(height: 240),
          const SizedBox(height: AppSpace.lg),
          const _Bone(height: 170),
        ],
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) => const AppCard(
    padding: EdgeInsets.all(AppSpace.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Bone(width: 96, height: 14),
        SizedBox(height: AppSpace.md),
        _Bone(width: 112, height: 30),
        SizedBox(height: AppSpace.sm),
        _Bone(width: 40, height: 12),
        SizedBox(height: AppSpace.md),
        _Bone(width: 56, height: 14),
      ],
    ),
  );
}

class _Bone extends StatelessWidget {
  const _Bone({this.width, required this.height});

  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    width: width ?? double.infinity,
    height: height,
    decoration: BoxDecoration(
      color: context.appPalette.fill,
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
  );
}

// ---------------------------------------------------------------------------
// Tafsilot oynasi.

class _DetailSheet extends StatelessWidget {
  const _DetailSheet({
    required this.kpi,
    required this.data,
    required this.args,
    required this.isBoss,
  });

  final _Kpi kpi;
  final OverviewData data;
  final OverviewArgs args;
  final bool isBoss;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final c = data.current;
    final prev = data.previous;
    final muted = TextStyle(fontSize: AppFont.body, color: p.muted);

    List<Widget> comparison(num Function(OverviewNumbers n) pick, bool money) {
      String fmt(num n) => money ? _sum(n) : _qty(n);
      final pr = previousRange(args.from, args.to);
      String range(String a, String b) =>
          a == b ? _fmtDate(a) : '${_fmtDate(a)} – ${_fmtDate(b)}';
      return [
        const SizedBox(height: AppSpace.lg),
        _DetailRow(
          StatsStrings.currentPeriod,
          fmt(pick(c)),
          sub: range(args.from, args.to),
        ),
        _DetailRow(
          StatsStrings.previousPeriod,
          prev == null ? '—' : fmt(pick(prev)),
          sub: range(pr.from, pr.to),
        ),
      ];
    }

    List<Widget> costShare(num v) {
      final total = (isBoss ? c.raw : 0) + c.expenses + c.wages;
      final pct = total <= 0 ? 0 : (v / total * 100).round();
      return [
        _DetailRow(_kpiTitle(kpi), _sum(v), bold: true),
        _DetailRow(StatsStrings.shareOfCosts, '$pct%'),
        _DetailRow(StatsStrings.totalCosts, _sum(total)),
      ];
    }

    final stages = data.stages;
    final stock = data.stock;
    final body = switch (kpi) {
      _Kpi.produced => [
        for (final m in data.models.where((m) => m.produced != 0))
          _DetailRow(m.name, _qty(m.produced)),
        _DetailRow(StatsStrings.total, _qty(c.produced), bold: true),
        ...comparison((n) => n.produced, false),
      ],
      _Kpi.sold => [
        _SalesList(args: args),
        ...comparison((n) => n.sold, false),
        _DetailRow(StatsStrings.revenue, _sum(c.revenue)),
        _DetailRow(
          '${StatsStrings.revenue} · ${StatsStrings.previousPeriod}',
          prev == null ? '—' : _sum(prev.revenue),
        ),
      ],
      _Kpi.inProcess =>
        stages == null
            ? [Text(StatsStrings.loadFailed, style: muted)]
            : [
                for (final s in stages.where((s) => s.stage != Stage.bichuv))
                  _DetailRow(
                    s.title,
                    _qty(s.inProcess),
                    sub: '${StatsStrings.waiting}: ${_qty(s.waiting)}',
                  ),
                _DetailRow(
                  StatsStrings.total,
                  _qty(data.inProcess ?? 0),
                  bold: true,
                ),
              ],
      _Kpi.inStock =>
        stock == null
            ? [Text(StatsStrings.loadFailed, style: muted)]
            : [
                for (final s in stock.where((s) => s.qty != 0))
                  _DetailRow(s.label, _qty(s.qty)),
                _DetailRow(
                  StatsStrings.total,
                  _qty(data.inStock ?? 0),
                  bold: true,
                ),
              ],
      _Kpi.raw => [...costShare(c.raw), ...comparison((n) => n.raw, true)],
      _Kpi.expenses => [
        ...costShare(c.expenses),
        ...comparison((n) => n.expenses, true),
      ],
      _Kpi.wages => [
        ...costShare(c.wages),
        ...comparison((n) => n.wages, true),
      ],
      _Kpi.profit => [
        _DetailRow(StatsStrings.revenue, _sum(c.revenue)),
        _DetailRow('− ${StatsStrings.kpiRaw}', _sum(c.raw)),
        _DetailRow('− ${StatsStrings.kpiExpenses}', _sum(c.expenses)),
        _DetailRow('− ${StatsStrings.kpiWages}', _sum(c.wages)),
        _DetailRow(
          '= ${StatsStrings.kpiProfit}',
          _sum(c.profit),
          bold: true,
          sub: StatsStrings.simpleProfitCaption,
        ),
        ...comparison((n) => n.profit, true),
      ],
    };

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          0,
          AppSpace.lg,
          AppSpace.xl,
        ),
        children: [
          Text(
            '${StatsStrings.details} · ${_kpiTitle(kpi)}',
            style: TextStyle(
              fontSize: AppFont.title,
              fontWeight: FontWeight.w700,
              color: p.text,
            ),
          ),
          const SizedBox(height: AppSpace.md),
          ...body,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value, {this.bold = false, this.sub});

  final String label;
  final String value;
  final bool bold;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final sub = this.sub;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm + 2),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: p.outline.withValues(alpha: bold ? 0.9 : 0.4),
            width: bold ? 1.5 : 0.5,
          ),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: AppFont.body,
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
                    color: p.text,
                  ),
                ),
                if (sub != null)
                  Text(
                    sub,
                    style: TextStyle(fontSize: AppFont.caption, color: p.muted),
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: AppFont.body,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              color: p.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Sotildi tafsiloti: `/sales` qatorlari + qalin "Jami".
class _SalesList extends ConsumerWidget {
  const _SalesList({required this.args});

  final OverviewArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.appPalette;
    final v = ref.watch(_salesDetailProvider(args));
    if (v.isLoading) {
      return Column(
        children: [
          for (var i = 0; i < 4; i++)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpace.xs + 2),
              child: _Bone(height: 22),
            ),
        ],
      );
    }
    if (v.hasError) {
      return Row(
        children: [
          Expanded(
            child: Text(
              StatsStrings.loadFailed,
              style: TextStyle(fontSize: AppFont.body, color: p.danger),
            ),
          ),
          TextButton(
            onPressed: () => ref.invalidate(_salesDetailProvider(args)),
            child: const Text(StatsStrings.retry),
          ),
        ],
      );
    }
    final rows = v.value ?? const <_SaleRow>[];
    final qty = rows.fold<num>(0, (s, r) => s + r.qty);
    final total = rows.fold<num>(0, (s, r) => s + r.totalUzs);
    return Column(
      children: [
        if (rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
            child: Text(
              StatsStrings.empty,
              style: TextStyle(fontSize: AppFont.body, color: p.muted),
            ),
          ),
        for (final r in rows)
          _DetailRow(
            '${r.date} · ${r.client}',
            _sum(r.totalUzs),
            sub: _qty(r.qty),
          ),
        _DetailRow(StatsStrings.total, _sum(total), sub: _qty(qty), bold: true),
      ],
    );
  }
}

/// Sof foyda qanday chiqdi: tushum − tannarx, marja va ustama. Har qatorda ⓘ.
class _ProfitBreakdown extends StatelessWidget {
  const _ProfitBreakdown({
    required this.revenue,
    required this.cost,
    required this.profit,
  });

  final num revenue;
  final num? cost;
  final num profit;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final cost = this.cost;
    Widget line(
      String label,
      String value,
      Explain e, {
      bool strong = false,
      Color? color,
    }) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppFont.body,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
                color: p.text,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: AppFont.body,
              fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
              color: color ?? p.text,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          InfoIcon(e),
        ],
      ),
    );
    return SectionCard(
      title: StatsStrings.profitHow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          line(
            StatsStrings.revenue,
            som(revenue),
            const Explain(
              title: 'Tushum',
              meaning: 'Shu davrda sotilgan mahsulot uchun olingan pul.',
              formula: "Tushum = har bir sotuv qatori: dona × narx (so'mda)",
              source:
                  'Faol (bekor qilinmagan) sotuvlar. Dollar narx sotuv kunidagi '
                  "kurs bilan so'mda yozilgan; asl dollar summa sotuv ichida "
                  "ko'rinadi.",
            ),
          ),
          if (cost != null)
            line(
              '− ${StatsStrings.soldCost}',
              som(cost),
              const Explain(
                title: 'Tannarx',
                meaning:
                    'Sotilgan mahsulot sizga necha pulga tushgani: mato, '
                    "bo'limlar ish haqi va qo'shimcha xarajat.",
                formula:
                    'Tannarx = sotilgan dona × 1 dona tannarxi '
                    "(mato + bo'limlar haqi + qo'shimcha xarajat)",
                source:
                    "Har sotilgan dona qaysi bichuvdan chiqqan bo'lsa, o'sha "
                    'bichuvning 1 dona tannarxi olinadi.',
              ),
            ),
          const Divider(height: 12),
          line(
            '= ${StatsStrings.netProfit}',
            som(profit),
            Explain(
              title: 'Sof foyda',
              meaning:
                  'Sotuvdan qolgan haqiqiy foyda: sotgan pulingizdan '
                  'mahsulot tannarxi ayrilgan.',
              formula: 'Sof foyda = Tushum − Tannarx',
              withNumbers: cost == null
                  ? null
                  : '${som(revenue)} − ${som(cost)} = ${som(profit)}',
              source: 'Faol sotuvlar va ularning tannarxi.',
            ),
            strong: true,
            color: profit < 0 ? p.danger : null,
          ),
          const SizedBox(height: 4),
          line(
            StatsStrings.marginLong,
            pctText(profit, revenue),
            marginExplain(profit, revenue),
          ),
          if (cost != null)
            line(
              StatsStrings.markupLong,
              pctText(profit, cost),
              markupExplain(profit, cost),
            ),
        ],
      ),
    );
  }
}
