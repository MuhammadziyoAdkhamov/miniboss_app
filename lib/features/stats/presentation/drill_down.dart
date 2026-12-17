import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/dio_client.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../data/repositories.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../sales/domain/sale.dart';
import '../../sales/presentation/sale_colors.dart';
import '../../sales/presentation/sale_widgets.dart' show SaleDetailScreen;
import '../../sales/sales_providers.dart' show filialNamesProvider;
import '../stats_strings.dart';
import 'explain.dart';
import 'overview_tab.dart' show statNum, statRows;

// ---------------------------------------------------------------------------
// "Ichiga kirish": har bir katta son qanday yig'ilganini pog'onama-pog'ona
// ko'rsatadi. Har sahifa pastida "Jami" va u yuqoridagi son bilan tengmi —
// teng bo'lmasa farq qizil bilan ochiq ko'rinadi (hech qachon yashirilmaydi).

/// Son turi: so'm yoki dona.
enum DrillUnit { money, pcs }

String drillFmt(num v, DrillUnit u) => u == DrillUnit.money
    ? formatSum(v.round())
    : '${groupDigits(v.round())} ${StatsStrings.pcs}';

/// Bitta qator. [value] — "Jami"ga qo'shiladigan son; [open] — ichkariroq.
class DrillRow {
  const DrillRow({
    required this.label,
    required this.value,
    this.sub,
    this.open,
    this.valueText,
  });

  final String label;
  final num value;
  final String? sub;

  /// Ko'rsatiladigan qiymat (masalan "−" belgisi bilan); bo'lmasa [value].
  final String? valueText;
  final Widget Function()? open;
}

/// Davr va filial: hamma pog'onada bir xil.
typedef DrillScope = ({int? filialId, String from, String to});

String drillPeriod(DrillScope s) => s.from == s.to
    ? formatDate(DateTime.parse(s.from))
    : '${formatDate(DateTime.parse(s.from))} – ${formatDate(DateTime.parse(s.to))}';

void pushDrill(BuildContext context, Widget page) =>
    Navigator.of(context).push(CupertinoPageRoute<void>(builder: (_) => page));

/// Umumiy sahifa: tepada katta son, ostida qatorlar, pastda Jami va tekshiruv.
class DrillPage extends ConsumerStatefulWidget {
  const DrillPage({
    super.key,
    required this.title,
    required this.scope,
    required this.load,
    required this.unit,
    this.expected,
    this.note,
    this.info,
  });

  final String title;
  final DrillScope scope;
  final DrillUnit unit;

  /// Yuqori pog'onadagi son: qatorlar yig'indisi shunga teng bo'lishi kerak.
  final num? expected;
  final String? note;

  /// Tepadagi ⓘ: bu son nima, qanday hisoblandi, qayerdan.
  final Explain? info;
  final Future<List<DrillRow>> Function(WidgetRef ref) load;

  @override
  ConsumerState<DrillPage> createState() => _DrillPageState();
}

class _DrillPageState extends ConsumerState<DrillPage> {
  late Future<List<DrillRow>> _rows = widget.load(ref);

  Future<void> _reload() async {
    final f = widget.load(ref);
    setState(() => _rows = f);
    await f.catchError((Object _) => const <DrillRow>[]);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final filial = widget.scope.filialId == null
        ? null
        : ref.watch(filialNamesProvider)[widget.scope.filialId];
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          if (widget.info != null) InfoIcon(widget.info!, size: 26),
          const SizedBox(width: 8),
        ],
      ),
      body: FutureBuilder<List<DrillRow>>(
        future: _rows,
        builder: (context, snap) {
          final head = <Widget>[
            Text(
              [drillPeriod(widget.scope), ?filial].join(' · '),
              style: TextStyle(fontSize: AppFont.body, color: p.muted),
            ),
            if (widget.expected != null)
              Text(
                drillFmt(widget.expected!, widget.unit),
                style: TextStyle(
                  fontSize: AppFont.headlineLarge,
                  fontWeight: FontWeight.w800,
                  color: p.text,
                ),
              ),
            if (widget.note != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  widget.note!,
                  style: TextStyle(fontSize: AppFont.caption, color: p.muted),
                ),
              ),
            const SizedBox(height: AppSpace.md),
          ];
          if (snap.hasError) {
            return _list(head, [
              Text(
                failureText(context, snap.error!),
                style: TextStyle(fontSize: AppFont.body, color: p.danger),
              ),
              TextButton(
                onPressed: _reload,
                child: const Text(StatsStrings.retry),
              ),
            ]);
          }
          if (!snap.hasData) {
            return _list(head, const [
              Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              ),
            ]);
          }
          final rows = snap.data!;
          final total = rows.fold<num>(0, (a, r) => a + r.value);
          return _list(head, [
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.md),
                child: Text(
                  StatsStrings.empty,
                  style: TextStyle(fontSize: AppFont.body, color: p.muted),
                ),
              ),
            for (final r in rows) _RowTile(row: r, unit: widget.unit),
            _TotalTile(
              total: total,
              expected: widget.expected,
              unit: widget.unit,
            ),
          ]);
        },
      ),
    );
  }

  Widget _list(List<Widget> head, List<Widget> body) => RefreshIndicator(
    onRefresh: _reload,
    child: ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: [...head, ...body],
    ),
  );
}

class _RowTile extends StatelessWidget {
  const _RowTile({required this.row, required this.unit});

  final DrillRow row;
  final DrillUnit unit;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final open = row.open;
    return InkWell(
      onTap: open == null ? null : () => pushDrill(context, open()),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: p.outline.withValues(alpha: 0.4),
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.label,
                    style: TextStyle(
                      fontSize: AppFont.body,
                      fontWeight: FontWeight.w600,
                      color: p.text,
                    ),
                  ),
                  if (row.sub != null)
                    Text(
                      row.sub!,
                      style: TextStyle(
                        fontSize: AppFont.caption,
                        color: p.muted,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              row.valueText ?? drillFmt(row.value, unit),
              style: TextStyle(
                fontSize: AppFont.body,
                fontWeight: FontWeight.w700,
                color: row.value < 0 ? p.danger : p.text,
              ),
            ),
            if (open != null)
              Icon(CupertinoIcons.chevron_right, size: 18, color: p.muted),
          ],
        ),
      ),
    );
  }
}

class _TotalTile extends StatelessWidget {
  const _TotalTile({
    required this.total,
    required this.expected,
    required this.unit,
  });

  final num total;
  final num? expected;
  final DrillUnit unit;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final e = expected;
    final diff = e == null ? 0 : total - e;
    final ok = diff.abs() < 1;
    return Container(
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.outline, width: 1.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  StatsStrings.total,
                  style: TextStyle(
                    fontSize: AppFont.body,
                    fontWeight: FontWeight.w800,
                    color: p.text,
                  ),
                ),
              ),
              Text(
                drillFmt(total, unit),
                style: TextStyle(
                  fontSize: AppFont.body,
                  fontWeight: FontWeight.w800,
                  color: p.text,
                ),
              ),
            ],
          ),
          if (e != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                ok
                    ? '✓ ${StatsStrings.drillMatches}'
                    : '${StatsStrings.drillDiff}: '
                          '${diff > 0 ? '+' : '−'}${drillFmt(diff.abs(), unit)} '
                          '(${StatsStrings.drillParent}: ${drillFmt(e, unit)})',
                style: TextStyle(
                  fontSize: AppFont.body,
                  fontWeight: FontWeight.w600,
                  color: ok ? p.success : p.danger,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ma'lumot: ro'yxat endpointlari, hamma sahifalar.

Future<List<Map<String, Object?>>> _all(
  WidgetRef ref,
  String path,
  Map<String, dynamic> q,
) async {
  final api = ref.read(apiClientProvider);
  final out = <Map<String, Object?>>[];
  for (var page = 1; page <= 40; page++) {
    final json = await api.get<dynamic>(
      path,
      query: {...q, 'page': page, 'limit': 500},
    );
    final items = statRows(json);
    out.addAll(items);
    final total = json is Map ? statNum(json['total']) : null;
    if (items.isEmpty || total == null || out.length >= total) break;
  }
  return out;
}

Map<String, dynamic> _q(DrillScope s) => {
  'filial_id': ?s.filialId,
  'from': s.from,
  'to': s.to,
};

Future<List<Sale>> _sales(WidgetRef ref, DrillScope s) async => [
  for (final j in await _all(ref, '/sales', {..._q(s), 'status': 'active'}))
    Sale.fromJson(j.cast<String, dynamic>()),
].where((x) => !x.isCancelled).toList();

/// Filial tanlansa — faqat shu filial mahsuloti (server ham shunday sanaydi).
Iterable<SaleItem> _items(Sale s, int? filial) =>
    filial == null ? s.items : s.items.where((i) => i.filialId == filial);

String _client(Sale s) =>
    (s.clientName ?? '').isEmpty ? StatsStrings.noClient : s.clientName!;

/// Narx o'z valyutasida (dollar o'girilmaydi).
String _price(SaleItem i) => formatMoney(i.price, i.currency);

// ---------------------------------------------------------------------------
// Sahifalar.

/// Tushum (so'm) yoki sotilgan dona: kunlar → sotuvlar → sotuv.
Widget salesDrill(DrillScope s, {required DrillUnit unit, num? expected}) {
  final title = unit == DrillUnit.money
      ? StatsStrings.revenue
      : StatsStrings.kpiSold;
  num of(Sale x) => unit == DrillUnit.money
      ? _items(x, s.filialId).fold<num>(0, (a, i) => a + i.amountUzs)
      : _items(x, s.filialId).fold<num>(0, (a, i) => a + i.qty);
  if (s.from == s.to) {
    return _salesDayPage(s, title, unit, expected, of);
  }
  return DrillPage(
    title: title,
    scope: s,
    unit: unit,
    expected: expected,
    info: salesInfo(unit),
    load: (ref) async {
      final sales = await _sales(ref, s);
      final byDay = <String, List<Sale>>{};
      for (final x in sales) {
        if (_items(x, s.filialId).isEmpty) continue;
        (byDay[x.date] ??= []).add(x);
      }
      final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
      return [
        for (final d in days)
          () {
            final list = byDay[d]!;
            final v = list.fold<num>(0, (a, x) => a + of(x));
            final day = (filialId: s.filialId, from: d, to: d);
            return DrillRow(
              label: formatDate(DateTime.parse(d)),
              sub: '${list.length} ${StatsStrings.salesWord}',
              value: v,
              open: () => _salesDayPage(day, title, unit, v, of),
            );
          }(),
      ];
    },
  );
}

Widget _salesDayPage(
  DrillScope s,
  String title,
  DrillUnit unit,
  num? expected,
  num Function(Sale) of,
) => DrillPage(
  title: title,
  scope: s,
  unit: unit,
  expected: expected,
  info: salesInfo(unit),
  load: (ref) async {
    final sales = await _sales(ref, s);
    return [
      for (final x in sales)
        if (_items(x, s.filialId).isNotEmpty)
          DrillRow(
            label: _client(x),
            sub: _saleSub(x, s.filialId),
            value: of(x),
            open: () => SaleDetailScreen(saleId: x.id),
          ),
    ];
  },
);

/// "1101 · Qizil 10, Oq 5 · 15 dona × 12 $".
String _saleSub(Sale x, int? filial) {
  final tags = ColorSaleTag.parse(x.note);
  String? colors(SaleItem i) {
    final t = tags
        .where((t) => t.modelId == i.modelId && t.filialId == i.filialId)
        .firstOrNull;
    if (t == null || t.colors.isEmpty) return null;
    return [for (final e in t.colors.entries) '${colorLabel(e.key)} ${e.value}']
        .join(', ');
  }

  return [
    for (final i in _items(x, filial))
      [
        i.modelName ?? '#${i.modelId}',
        ?colors(i),
        '${groupDigits(i.qty)} ${StatsStrings.pcs} × ${_price(i)}',
      ].join(' · '),
  ].join('\n');
}

/// Sof foyda (sotuv − tannarx): modellar → sotuv qatorlari.
Widget profitDrill(DrillScope s, {num? expected}) => DrillPage(
  title: StatsStrings.netProfit,
  scope: s,
  unit: DrillUnit.money,
  expected: expected,
  note: StatsStrings.netProfitHint,
  info: const Explain(
    title: 'Sof foyda, modellar bo\'yicha',
    meaning:
        'Har model sotuvidan qolgan foyda. Qatorda: dona, tushum, tannarx, '
        'marja va ustama.',
    formula:
        'Foyda = Tushum − Tannarx · Marja = Foyda ÷ Tushum × 100 · '
        'Ustama = Foyda ÷ Tannarx × 100',
    source: 'Shu davrdagi faol sotuvlar qatorlari va ularning tannarxi.',
  ),
  load: (ref) async {
    final d = await ref.read(statsRepositoryProvider).get('profit', _q(s));
    final rows = d is Map ? statRows(d['by_model']) : <Map<String, Object?>>[];
    return [
      for (final r in rows)
        () {
          final rev = statNum(r['revenue_uzs']) ?? 0;
          final cost = statNum(r['cost_uzs']) ?? 0;
          final pr = statNum(r['profit_uzs']) ?? 0;
          final mid = statNum(r['model_id'])?.toInt();
          return DrillRow(
            label: (r['model_name'] ?? '#$mid').toString(),
            sub:
                '${groupDigits((statNum(r['qty']) ?? 0).round())} '
                '${StatsStrings.pcs} · ${StatsStrings.revenue} ${formatSum(rev.round())}'
                ' · ${StatsStrings.soldCost} ${formatSum(cost.round())}'
                '\n${StatsStrings.marginShort} ${pctText(pr, rev)}'
                ' · ${StatsStrings.markupShort} ${pctText(pr, cost)}',
            value: pr,
            open: mid == null
                ? null
                : () => _profitItems(s, mid, r['model_name']?.toString(), pr),
          );
        }(),
    ];
  },
);

Widget _profitItems(
  DrillScope s,
  int modelId,
  String? name,
  num expected,
) => DrillPage(
  title: name ?? '#$modelId',
  scope: s,
  unit: DrillUnit.money,
  expected: expected,
  note: StatsStrings.netProfitHint,
  info: const Explain(
    title: 'Model foydasi, sotuvlar bo\'yicha',
    meaning: 'Shu modelning har bir sotilgan qatori va undan qolgan foyda.',
    formula: 'Foyda = dona × narx − tannarx',
    source: 'Faol sotuvlar; tannarx — o\'sha donalar chiqqan bichuvdan.',
  ),
  load: (ref) async {
    final sales = await _sales(ref, s);
    return [
      for (final x in sales)
        for (final i in _items(x, s.filialId))
          if (i.modelId == modelId)
            DrillRow(
              label: '${formatDate(DateTime.parse(x.date))} · ${_client(x)}',
              sub:
                  '${groupDigits(i.qty)} ${StatsStrings.pcs} × ${_price(i)}'
                  ' = ${formatSum(i.amountUzs)}'
                  ' · ${StatsStrings.soldCost} '
                  '${i.costUzs == null ? '—' : formatSum(i.costUzs!)}'
                  '${i.costUzs == null ? '' : '\n${StatsStrings.marginShort} ${pctText(i.amountUzs - i.costUzs!, i.amountUzs)} · ${StatsStrings.markupShort} ${pctText(i.amountUzs - i.costUzs!, i.costUzs!)}'}',
              value: i.profitUzs ?? (i.amountUzs - (i.costUzs ?? 0)),
              open: () => SaleDetailScreen(saleId: x.id),
            ),
    ];
  },
);

/// Xarajat: nomlar → yozuvlar.
Widget expensesDrill(DrillScope s, {num? expected}) => DrillPage(
  title: StatsStrings.kpiExpenses,
  info: expensesInfo,
  scope: s,
  unit: DrillUnit.money,
  expected: expected,
  load: (ref) async {
    final rows = await _all(ref, '/expenses', _q(s));
    final byName = <String, List<Map<String, Object?>>>{};
    for (final r in rows) {
      (byName['${r['name'] ?? '—'}'] ??= []).add(r);
    }
    num sum(List<Map<String, Object?>> l) =>
        l.fold<num>(0, (a, r) => a + (statNum(r['amount_uzs']) ?? 0));
    final names = byName.keys.toList()
      ..sort((a, b) => sum(byName[b]!).compareTo(sum(byName[a]!)));
    return [
      for (final n in names)
        DrillRow(
          label: n,
          sub: '${byName[n]!.length} ${StatsStrings.entries}',
          value: sum(byName[n]!),
          open: () => DrillPage(
            title: n,
            scope: s,
            unit: DrillUnit.money,
            expected: sum(byName[n]!),
            load: (_) async => [
              for (final r in byName[n]!)
                DrillRow(
                  label: _date(r['date']),
                  sub: _orig(r['amount'], r['currency'], r['note']),
                  value: statNum(r['amount_uzs']) ?? 0,
                ),
            ],
          ),
        ),
    ];
  },
);

/// Xomashyo xaridi: kirimlar (lot).
Widget rawDrill(DrillScope s, {num? expected}) => DrillPage(
  title: StatsStrings.kpiRaw,
  info: rawInfo,
  scope: s,
  unit: DrillUnit.money,
  expected: expected,
  load: (ref) async => [
    for (final r in await _all(ref, '/raw-materials', _q(s)))
      DrillRow(
        label: [
          '${r['name'] ?? '—'}',
          if ('${r['color'] ?? ''}'.isNotEmpty) '${r['color']}',
        ].join(' · '),
        sub:
            '${_date(r['date'])} · ${r['weight_kg']} kg × '
            '${formatMoney('${r['price_per_kg'] ?? 0}', '${r['currency'] ?? 'UZS'}')}',
        value: statNum(r['total_uzs']) ?? 0,
      ),
  ],
);

/// Ish haqi: hodimlar → ish yozuvlari.
Widget wagesDrill(DrillScope s, {num? expected}) => DrillPage(
  title: StatsStrings.kpiWages,
  info: wagesInfo,
  scope: s,
  unit: DrillUnit.money,
  expected: expected,
  note: StatsStrings.wagesNote,
  load: (ref) async {
    final d = await ref.read(statsRepositoryProvider).get('workers', _q(s));
    final rows = d is Map ? statRows(d['ranking']) : <Map<String, Object?>>[];
    return [
      for (final r in rows)
        if ((statNum(r['earned_uzs']) ?? 0) != 0)
          () {
            final id = statNum(r['worker_id'])?.toInt();
            final earned = statNum(r['earned_uzs']) ?? 0;
            final adv = statNum(r['advances_uzs']) ?? 0;
            final name = '${r['full_name'] ?? '—'}';
            return DrillRow(
              label: name,
              sub: [
                Stage.tryParse('${r['position']}')?.position,
                '${groupDigits((statNum(r['qty']) ?? 0).round())} ${StatsStrings.pcs}',
                if (adv != 0)
                  '${StatsStrings.advance} ${formatSum(adv.round())}',
              ].whereType<String>().join(' · '),
              value: earned,
              open: id == null ? null : () => _workerWorks(s, id, name, earned),
            );
          }(),
    ];
  },
);

Widget _workerWorks(
  DrillScope s,
  int workerId,
  String name,
  num expected,
) => DrillPage(
  title: name,
  scope: s,
  unit: DrillUnit.money,
  expected: expected,
  load: (ref) async {
    final rows = await _all(ref, '/stage-works', {
      ..._q(s),
      'worker_id': workerId,
    });
    rows.sort((a, b) => '${b['date']}'.compareTo('${a['date']}'));
    return [
      for (final r in rows)
        DrillRow(
          label:
              '${_date(r['date'])} · '
              '${Stage.tryParse('${r['stage']}')?.title ?? r['stage']}',
          sub:
              '${groupDigits((statNum(r['qty']) ?? 0).round())} ${StatsStrings.pcs}'
              ' × ${formatSum((statNum(r['rate_uzs']) ?? 0).round())}',
          value: statNum(r['amount_uzs']) ?? 0,
        ),
    ];
  },
);

/// Ishlab chiqarildi (upakovka): modellar.
Widget producedDrill(DrillScope s, {num? expected}) => DrillPage(
  title: StatsStrings.kpiProduced,
  info: producedInfo,
  scope: s,
  unit: DrillUnit.pcs,
  expected: expected,
  load: (ref) async {
    final d = await ref.read(statsRepositoryProvider).get('production', _q(s));
    final rows = d is Map ? statRows(d['by_model']) : <Map<String, Object?>>[];
    return [
      for (final r in rows)
        if ((statNum(r['produced']) ?? 0) != 0)
          DrillRow(
            label: '${r['model_name'] ?? '#${r['model_id']}'}',
            sub: [
              if ((statNum(r['cut']) ?? 0) != 0)
                '${StatsStrings.cut} ${groupDigits(statNum(r['cut'])!.round())}',
              if ((statNum(r['brak']) ?? 0) != 0)
                '${StatsStrings.brak} ${groupDigits(statNum(r['brak'])!.round())}',
            ].join(' · '),
            value: statNum(r['produced']) ?? 0,
          ),
    ];
  },
);

/// Ombordagi tayyor mahsulot: modellar → filiallar.
Widget stockDrill({int? filialId, num? expected}) {
  final t = apiDate(today());
  final s = (filialId: filialId, from: t, to: t);
  return DrillPage(
    title: StatsStrings.kpiInStock,
    info: stockInfo,
    scope: s,
    unit: DrillUnit.pcs,
    expected: expected,
    load: (ref) async {
      final api = ref.read(apiClientProvider);
      final rows = statRows(
        await api.get<dynamic>('/stock', query: {'filial_id': ?filialId}),
      );
      final names = ref.read(filialNamesProvider);
      final byModel = <String, List<Map<String, Object?>>>{};
      for (final r in rows) {
        final label = [
          '${r['model_name'] ?? '#${r['model_id']}'}',
          if ('${r['color'] ?? ''}'.isNotEmpty) '${r['color']}',
        ].join(' · ');
        (byModel[label] ??= []).add(r);
      }
      num sum(List<Map<String, Object?>> l) =>
          l.fold<num>(0, (a, r) => a + (statNum(r['qty']) ?? 0));
      return [
        for (final e in byModel.entries)
          DrillRow(
            label: e.key,
            sub: e.value.length > 1
                ? '${e.value.length} ${StatsStrings.filials}'
                : names[statNum(e.value.first['filial_id'])?.toInt()],
            value: sum(e.value),
            open: e.value.length < 2
                ? null
                : () => DrillPage(
                    title: e.key,
                    scope: s,
                    unit: DrillUnit.pcs,
                    expected: sum(e.value),
                    load: (_) async => [
                      for (final r in e.value)
                        DrillRow(
                          label:
                              names[statNum(r['filial_id'])?.toInt()] ??
                              '#${r['filial_id']}',
                          value: statNum(r['qty']) ?? 0,
                        ),
                    ],
                  ),
          ),
      ];
    },
  );
}

/// Sodda foyda = tushum − xomashyo − xarajat − ish haqi; har biri ichiga.
Widget simpleProfitDrill(
  DrillScope s, {
  required num revenue,
  required num raw,
  required num expenses,
  required num wages,
  num? expected,
}) => DrillPage(
  title: StatsStrings.kpiProfit,
  info: simpleProfitInfo,
  scope: s,
  unit: DrillUnit.money,
  expected: expected,
  note: StatsStrings.simpleProfitCaption,
  load: (_) async => [
    DrillRow(
      label: StatsStrings.revenue,
      value: revenue,
      valueText: '+ ${formatSum(revenue.round())}',
      open: () => salesDrill(s, unit: DrillUnit.money, expected: revenue),
    ),
    DrillRow(
      label: StatsStrings.kpiRaw,
      value: -raw,
      valueText: '− ${formatSum(raw.round())}',
      open: () => rawDrill(s, expected: raw),
    ),
    DrillRow(
      label: StatsStrings.kpiExpenses,
      value: -expenses,
      valueText: '− ${formatSum(expenses.round())}',
      open: () => expensesDrill(s, expected: expenses),
    ),
    DrillRow(
      label: StatsStrings.kpiWages,
      value: -wages,
      valueText: '− ${formatSum(wages.round())}',
      open: () => wagesDrill(s, expected: wages),
    ),
  ],
);

String _date(Object? v) {
  final d = DateTime.tryParse('${v ?? ''}');
  return d == null ? '${v ?? ''}' : formatDate(d);
}

/// Asl summa o'z valyutasida (so'mdan boshqa bo'lsa) va izoh.
String? _orig(Object? amount, Object? currency, Object? note) {
  final c = '${currency ?? 'UZS'}'.toUpperCase();
  final parts = [
    if (c != 'UZS' && amount != null) formatMoney('$amount', c),
    if ('${note ?? ''}'.trim().isNotEmpty) '$note'.trim(),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

Explain salesInfo(DrillUnit u) => u == DrillUnit.money
    ? const Explain(
        title: 'Tushum',
        meaning: 'Sotilgan mahsulot uchun olingan pul.',
        formula: "Tushum = har bir sotuv qatori: dona × narx (so'mda)",
        source:
            'Faol sotuvlar (/sales). Filial tanlansa — faqat shu filial '
            "mahsuloti. Dollar narx o'z valyutasida yozilgan.",
      )
    : const Explain(
        title: 'Sotilgan dona',
        meaning: 'Shu davrda nechta dona mahsulot sotilgani.',
        formula: 'Sotildi = har bir sotuv qatoridagi dona yig\'indisi',
        source: 'Faol sotuvlar (/sales). Bekor qilinganlari kirmaydi.',
      );

const expensesInfo = Explain(
  title: 'Xarajatlar',
  meaning: 'Shu davrda yozilgan xarajatlar (rezinka, svet, ijara va h.k.).',
  formula: "Xarajat = har bir yozuv summasi (so'mda)",
  source:
      "Xarajatlar ro'yxati (/expenses), nomi bo'yicha guruhlangan. Dollarda "
      "yozilgani o'z summasi bilan yonida ko'rinadi.",
);

const rawInfo = Explain(
  title: 'Xomashyo xaridi',
  meaning: 'Shu davrda sotib olingan mato va xomashyo puli.',
  formula: 'Xarid = kg × 1 kg narxi (har bir kirim)',
  source: "Xomashyo kirimlari (/raw-materials), kirim sanasi bo'yicha.",
);

const wagesInfo = Explain(
  title: 'Ish haqi',
  meaning: 'Shu davrda hodimlar qilgan ish uchun yozilgan haq.',
  formula: 'Ish haqi = dona × stavka (har bir ish yozuvi)',
  source:
      "Bo'limlardagi ish yozuvlari (/stage-works). Avans va berilgan oylik "
      "bu songa ta'sir qilmaydi — ular Oylik bo'limida.",
);

const producedInfo = Explain(
  title: 'Ishlab chiqarildi',
  meaning: 'Upakovkadan o\'tib omborga tushgan tayyor mahsulot.',
  formula: 'Ishlab chiqarildi = Upakovka bo\'limida sanalgan dona',
  source: 'Upakovka ish yozuvlari, model bo\'yicha.',
);

const stockInfo = Explain(
  title: 'Omborda',
  meaning: 'Hozir filial omborida turgan tayyor mahsulot.',
  formula: "Omborda = filial omboridagi har bir model qoldig'i yig'indisi",
  source:
      "Filial ombori qoldig'i (/stock). Sotuvchilar qo'lidagi mahsulot bu "
      'songa kirmaydi.',
);

const simpleProfitInfo = Explain(
  title: 'Kirim − chiqim',
  meaning:
      'Shu davrda kirgan pul (tushum) va chiqqan pul (xomashyo, xarajat, ish '
      'haqi) farqi. Bu kassa usuli: omborda qolgan mahsulot hisobga olinmaydi, '
      'shuning uchun Sof foydadan farq qiladi.',
  formula: 'Kirim − chiqim = Tushum − Xomashyo − Xarajat − Ish haqi',
  source: "Har bir qatorni bosib, o'z ro'yxatigacha kirish mumkin.",
);
