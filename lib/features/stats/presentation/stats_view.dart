import 'dart:convert';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/dash_kit.dart';
import '../../../core/widgets/ios_kit.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart';
import '../../../theme/tokens.dart';
import '../stats_strings.dart';

/// Kalitni o'qiladigan nomga: ma'lum lug'at yoki `a_b` → "A b".
String humanizeKey(String key) {
  final known = StatsStrings.labels[key];
  if (known != null) return known;
  var k = key;
  for (final suffix in const ['_uzs', '_kg', '_usd']) {
    if (k.endsWith(suffix)) {
      final base =
          StatsStrings.labels[k.substring(0, k.length - suffix.length)];
      if (base != null) return base;
    }
  }
  final words = k
      .split(RegExp(r'[_\s]+'))
      .where((w) => w.isNotEmpty)
      .map(
        (w) => switch (w.toLowerCase()) {
          'lot' || 'partiya' || 'batch' => 'ish',
          'uzs' => "so'm",
          _ => w,
        },
      )
      .toList();
  if (words.isEmpty) return key;
  final s = words.join(' ');
  return '${s[0].toUpperCase()}${s.substring(1)}';
}

/// Faqat Boshliqqa ko'rinadigan kalitlar: sotuv, tannarx, foyda va xomashyo
/// puli (egasining qarori, 16.12).
const _bossOnlyKeys = {
  'sold_qty',
  'sales',
  'sales_count',
  'revenue_uzs',
  'raw_purchase_uzs',
  'raw_uzs',
  'remaining_uzs',
  'cost_uzs',
  'unit_cost_uzs',
  'cost_of_goods_uzs',
  'value_uzs',
  'avg_cost_uzs',
  'finished_value_uzs',
  'net_profit_uzs',
  'simple_profit_uzs',
  'profit_uzs',
};

/// `/stats/*` javobidan [_bossOnlyKeys] ni (har qanday chuqurlikda) oladi.
Object? withoutBossOnly(Object? data) => switch (data) {
  final Map<dynamic, dynamic> m => {
    for (final e in m.entries)
      if (!_bossOnlyKeys.contains(e.key)) e.key: withoutBossOnly(e.value),
  },
  final List<dynamic> l => [for (final e in l) withoutBossOnly(e)],
  _ => data,
};

num? _asNum(Object? v) {
  if (v is num) return v;
  if (v is String) return num.tryParse(v.trim());
  return null;
}

bool _isScalar(Object? v) => v == null || v is num || v is String || v is bool;

bool _isDateKey(String k) =>
    k == 'date' ||
    k == 'day' ||
    k == 'month' ||
    k == 'at' ||
    k.endsWith('_date');

bool _isIdKey(String k) => k == 'id' || k.endsWith('_id');

/// Qiymatni kalit qo'shimchasiga qarab formatlaydi. Hech qachon yiqilmaydi.
String formatStatValue(String key, Object? value) {
  try {
    if (value == null) return '—';
    if (value is bool) return value ? 'Ha' : "Yo'q";
    final n = _asNum(value);
    // Model nomi "1101" ham bo'ladi: nom son kabi yozilmaydi.
    if (n != null && !_isIdKey(key) && !_labelKeys.contains(key)) {
      if (key.endsWith('_uzs')) return formatSum(n.round());
      if (key.endsWith('_usd')) return formatUsd(n.toString());
      if (key.endsWith('_kg')) return formatKg(n.toString());
      if (key.endsWith('_pct') || key.endsWith('_percent')) {
        return '${formatDecimal(n.toString())} %';
      }
      if (n is int) return groupDigits(n);
      return formatDecimal(n.toString());
    }
    if (value is String) {
      final stage = Stage.tryParse(value);
      if (stage != null) return stage.title;
      if (RegExp(r'^\d{4}-\d{2}-\d{2}T').hasMatch(value)) {
        final d = DateTime.tryParse(value);
        if (d != null) return formatDateTime(d);
      }
      if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) {
        final d = DateTime.tryParse(value);
        if (d != null) return formatDate(d);
      }
      return value;
    }
    return jsonEncode(value);
  } catch (_) {
    return value.toString();
  }
}

/// `/stats/*` javobini umumiy ko'rinishda chizadi: sonlar — kartalar,
/// ro'yxatlar — jadval (+ sana bo'yicha grafik), ichki obyektlar — bo'lim.
class StatsView extends StatelessWidget {
  const StatsView({super.key, required this.data});

  final Object? data;

  @override
  Widget build(BuildContext context) {
    try {
      return _node(context, data, depth: 0);
    } catch (_) {
      return _RawText(data);
    }
  }
}

Widget _node(
  BuildContext context,
  Object? data, {
  required int depth,
  String? key,
}) {
  if (data is Map) {
    return _MapView(
      map: data.map((k, v) => MapEntry(k.toString(), v)),
      depth: depth,
    );
  }
  if (data is List) return _ListView(list: data, keyName: key);
  return Text(formatStatValue(key ?? '', data));
}

class _MapView extends StatelessWidget {
  const _MapView({required this.map, required this.depth});

  final Map<String, Object?> map;
  final int depth;

  @override
  Widget build(BuildContext context) {
    final scalars = <MapEntry<String, Object?>>[];
    final nested = <MapEntry<String, Object?>>[];
    for (final e in map.entries) {
      if (_isScalar(e.value)) {
        // Davr chegaralari tepada tanlangan, qayta ko'rsatilmaydi.
        if (!_isIdKey(e.key) && e.key != 'from' && e.key != 'to') {
          scalars.add(e);
        }
      } else {
        nested.add(e);
      }
    }
    // Eng muhim son katta rangli kartada (faqat eng yuqori darajada).
    MapEntry<String, Object?>? hero;
    if (depth == 0) {
      for (final k in _heroKeys) {
        final i = scalars.indexWhere(
          (e) => e.key == k && _asNum(e.value) != null,
        );
        if (i >= 0) {
          hero = scalars.removeAt(i);
          break;
        }
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hero != null) ...[
          _HeroStat(entry: hero),
          if (scalars.isNotEmpty) const SizedBox(height: AppSpace.md),
        ],
        if (scalars.isNotEmpty) _CardGrid(entries: scalars),
        for (final e in nested) ...[
          _SectionTitle(e.key),
          _safe(
            () => _node(context, e.value, depth: depth + 1, key: e.key),
            e.value,
          ),
        ],
      ],
    );
  }
}

/// Katta kartaga chiqadigan kalitlar, muhimlik tartibida.
const _heroKeys = [
  'net_profit_uzs',
  'profit_uzs',
  'revenue_uzs',
  'balance_uzs',
  'total_uzs',
  'wages_uzs',
  'amount_uzs',
  'produced_qty',
  'total_qty',
  'sold_qty',
];

/// Son va birlik alohida: ("912 000 000", "so'm").
(String, String?) splitStat(String key, Object? value) {
  final n = _asNum(value);
  if (n == null || _isIdKey(key)) return (formatStatValue(key, value), null);
  try {
    if (key.endsWith('_uzs')) return (groupDigits(n.round()), "so'm");
    if (key.endsWith('_kg')) return (formatDecimal(n.toString()), 'kg');
    if (key.endsWith('_pct') || key.endsWith('_percent')) {
      return (formatDecimal(n.toString()), '%');
    }
    if (key.contains('qty') || key == 'qty') {
      return (groupDigits(n.round()), 'dona');
    }
  } catch (_) {
    // Pastdagi umumiy ko'rinish.
  }
  return (formatStatValue(key, value), null);
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.entry});

  final MapEntry<String, Object?> entry;

  @override
  Widget build(BuildContext context) {
    final (v, unit) = splitStat(entry.key, entry.value);
    final n = _asNum(entry.value) ?? 0;
    final color = n < 0
        ? AppColors.red
        : entry.key.contains('profit') || entry.key.contains('revenue')
        ? AppColors.deepGreen
        : AppColors.deepBlue;
    return HeroCard(
      label: humanizeKey(entry.key),
      value: v,
      unit: unit,
      color: color,
    );
  }
}

Widget _safe(Widget Function() build, Object? raw) {
  try {
    return build();
  } catch (_) {
    return _RawText(raw);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.keyName);

  final String keyName;

  @override
  Widget build(BuildContext context) {
    final stage = Stage.tryParse(keyName);
    if (stage == null) return DashHeader(humanizeKey(keyName));
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, AppSpace.xl, 2, AppSpace.md),
      child: Row(
        children: [
          StageBadge(stage, size: 26),
          const SizedBox(width: AppSpace.sm),
          Text(
            stage.title,
            style: TextStyle(
              fontSize: AppFont.title,
              fontWeight: FontWeight.w800,
              color: stage.color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CardGrid extends StatelessWidget {
  const _CardGrid({required this.entries});

  final List<MapEntry<String, Object?>> entries;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) => TwoColumns(
        columns: c.maxWidth >= 600 ? 4 : 2,
        children: [
          for (final e in entries) _StatCard(keyName: e.key, value: e.value),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.keyName, required this.value});

  final String keyName;
  final Object? value;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final n = _asNum(value);
    final negative = n != null && n < 0 && keyName.endsWith('_uzs');
    final (v, unit) = splitStat(keyName, value);
    final stage = Stage.tryParse(keyName);
    return StatTile(
      label: stage?.title ?? humanizeKey(keyName),
      value: v,
      unit: unit,
      valueColor: negative ? p.danger : stage?.color,
      note: keyName == 'simple_profit_uzs'
          ? StatsStrings.simpleProfitCaption
          : null,
    );
  }
}

class _ListView extends StatelessWidget {
  const _ListView({required this.list, this.keyName});

  final List<Object?> list;
  final String? keyName;

  @override
  Widget build(BuildContext context) {
    if (list.isEmpty) {
      return Text(
        StatsStrings.empty,
        style: TextStyle(
          fontSize: AppFont.body,
          color: context.appPalette.muted,
        ),
      );
    }
    if (list.every((e) => e is Map)) {
      final rows = [
        for (final e in list)
          (e! as Map).map((k, v) => MapEntry(k.toString(), v)),
      ];
      return _TableWithChart(rows: rows);
    }
    return Wrap(
      spacing: AppSpace.sm,
      runSpacing: AppSpace.sm,
      children: [
        for (final e in list)
          Chip(
            label: Text(
              _isScalar(e) ? formatStatValue(keyName ?? '', e) : jsonEncode(e),
            ),
          ),
      ],
    );
  }
}

/// Nom ustunlari, muhimlik tartibida.
const _labelKeys = [
  'model_name',
  'full_name',
  'worker_name',
  'name',
  'filial_name',
  'stage',
  'category',
  'material',
  'batch_code',
  'code',
  'color',
];

/// Ustunlar uchun ranglar (bo'lim bo'lmasa).
const _seriesColors = [
  AppColors.blue,
  AppColors.green,
  AppColors.orange,
  AppColors.purple,
  AppColors.teal,
  AppColors.pink,
  AppColors.indigo,
  AppColors.brown,
];

/// Ro'yxat: sana bo'lsa — grafik; nom bo'lsa — rangli ustunlar (eng
/// kattalari) va qator kartalari. Excel jadvali o'rniga telefonda o'qiladi.
class _TableWithChart extends StatelessWidget {
  const _TableWithChart({required this.rows});

  final List<Map<String, Object?>> rows;

  @override
  Widget build(BuildContext context) {
    final columns = <String>[];
    for (final r in rows) {
      for (final k in r.keys) {
        if (!columns.contains(k)) columns.add(k);
      }
    }
    String? dateKey;
    for (final c in columns) {
      if (_isDateKey(c)) {
        dateKey = c;
        break;
      }
    }
    final numericKeys = columns
        .where(
          (c) =>
              c != dateKey &&
              !_isIdKey(c) &&
              !_labelKeys.contains(c) &&
              rows.every((r) => r[c] == null || _asNum(r[c]) != null),
        )
        .where((c) => rows.any((r) => _asNum(r[c]) != null))
        .toList();
    String? mainKey;
    for (final k in const [
      'net_profit_uzs',
      'profit_uzs',
      'revenue_uzs',
      'total_uzs',
      'amount_uzs',
      'earned_uzs',
      'wages_uzs',
    ]) {
      if (numericKeys.contains(k)) {
        mainKey = k;
        break;
      }
    }
    mainKey ??= numericKeys.firstWhere(
      (k) => k.endsWith('_uzs'),
      orElse: () => numericKeys.firstWhere(
        (k) => k.contains('qty'),
        orElse: () => numericKeys.isEmpty ? '' : numericKeys.first,
      ),
    );
    if (mainKey.isEmpty) mainKey = null;

    String? labelKey;
    for (final k in _labelKeys) {
      if (columns.contains(k)) {
        labelKey = k;
        break;
      }
    }
    labelKey ??= columns.firstWhere(
      (c) =>
          c != dateKey &&
          !_isIdKey(c) &&
          !numericKeys.contains(c) &&
          rows.any((r) => r[c] is String),
      orElse: () => '',
    );
    if (labelKey.isEmpty) labelKey = null;

    final showLine = dateKey != null && mainKey != null && rows.length >= 2;
    final showBars =
        !showLine && labelKey != null && mainKey != null && rows.length >= 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showLine) ...[
          _safe(
            () => _LineChartBox(
              rows: rows,
              dateKey: dateKey!,
              valueKey: mainKey!,
            ),
            null,
          ),
          const SizedBox(height: AppSpace.md),
        ],
        if (showBars) ...[
          _safe(
            () =>
                _RankBars(rows: rows, labelKey: labelKey!, valueKey: mainKey!),
            null,
          ),
          const SizedBox(height: AppSpace.md),
        ],
        _RowCards(
          rows: rows,
          titleKey: labelKey ?? dateKey,
          mainKey: mainKey,
          otherKeys: [
            for (final c in columns)
              if (c != labelKey &&
                  c != mainKey &&
                  c != dateKey &&
                  !(_isIdKey(c) && labelKey != null))
                c,
            if (labelKey != null && dateKey != null) dateKey,
          ],
        ),
      ],
    );
  }
}

/// Eng katta 8 qiymat: gorizontal rangli ustunlar.
class _RankBars extends StatelessWidget {
  const _RankBars({
    required this.rows,
    required this.labelKey,
    required this.valueKey,
  });

  final List<Map<String, Object?>> rows;
  final String labelKey;
  final String valueKey;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final sorted = [...rows]
      ..sort(
        (a, b) =>
            (_asNum(b[valueKey]) ?? 0).compareTo(_asNum(a[valueKey]) ?? 0),
      );
    final top = sorted.take(8).toList();
    final maxV = top
        .map((r) => (_asNum(r[valueKey]) ?? 0).abs())
        .fold<num>(0, math.max);
    return SectionCard(
      title: '${humanizeKey(valueKey)} · eng kattalari',
      child: Column(
        children: [
          for (final (i, r) in top.indexed)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpace.xs + 1),
              child: Builder(
                builder: (context) {
                  final raw = r[labelKey];
                  final stage = raw is String ? Stage.tryParse(raw) : null;
                  final color =
                      stage?.color ?? _seriesColors[i % _seriesColors.length];
                  final v = _asNum(r[valueKey]) ?? 0;
                  final share = maxV <= 0 ? 0.0 : (v.abs() / maxV).toDouble();
                  final (text, unit) = splitStat(valueKey, r[valueKey]);
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              formatStatValue(labelKey, raw),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: AppFont.caption,
                                fontWeight: FontWeight.w600,
                                color: p.text,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpace.sm),
                          Text(
                            unit == null ? text : '$text $unit',
                            style: TextStyle(
                              fontSize: AppFont.caption,
                              fontWeight: FontWeight.w800,
                              color: v < 0 ? p.danger : p.text,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.xs),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                        child: LinearProgressIndicator(
                          value: share.clamp(0, 1),
                          minHeight: 10,
                          color: v < 0 ? p.danger : color,
                          backgroundColor: p.fill,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

/// Har qator alohida karta: nom, asosiy son o'ngda, qolganlari ostida.
/// Ko'p bo'lsa avval 15 tasi, "Yana N ta" bilan ochiladi.
class _RowCards extends StatefulWidget {
  const _RowCards({
    required this.rows,
    required this.titleKey,
    required this.mainKey,
    required this.otherKeys,
  });

  final List<Map<String, Object?>> rows;
  final String? titleKey;
  final String? mainKey;
  final List<String> otherKeys;

  @override
  State<_RowCards> createState() => _RowCardsState();
}

class _RowCardsState extends State<_RowCards> {
  static const _first = 15;
  bool _all = false;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final rows = widget.rows;
    final shown = _all ? rows : rows.take(_first).toList();
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, r) in shown.indexed) ...[
            if (i > 0) Divider(height: 1, indent: 16, color: p.fill),
            _RowCard(
              row: r,
              titleKey: widget.titleKey,
              mainKey: widget.mainKey,
              otherKeys: widget.otherKeys,
            ),
          ],
          if (!_all && rows.length > _first)
            TextButton(
              onPressed: () => setState(() => _all = true),
              child: Text('Yana ${rows.length - _first} ta'),
            ),
        ],
      ),
    );
  }
}

class _RowCard extends StatelessWidget {
  const _RowCard({
    required this.row,
    required this.titleKey,
    required this.mainKey,
    required this.otherKeys,
  });

  final Map<String, Object?> row;
  final String? titleKey;
  final String? mainKey;
  final List<String> otherKeys;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final raw = titleKey == null ? null : row[titleKey];
    final stage = raw is String ? Stage.tryParse(raw) : null;
    final title = titleKey == null ? null : formatStatValue(titleKey!, raw);
    final main = mainKey;
    final mainN = main == null ? null : _asNum(row[main]);
    final details = [
      for (final k in otherKeys)
        if (row[k] != null && _isScalar(row[k]))
          '${humanizeKey(k)}: ${formatStatValue(k, row[k])}'
        else if (row[k] != null)
          '${humanizeKey(k)}: ${jsonEncode(row[k])}',
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (stage != null) ...[
                StageBadge(stage, size: 26),
                const SizedBox(width: AppSpace.sm),
              ],
              Expanded(
                child: Text(
                  title ?? '',
                  style: TextStyle(
                    fontSize: AppFont.body,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                  ),
                ),
              ),
              if (main != null) ...[
                const SizedBox(width: AppSpace.sm),
                Text(
                  formatStatValue(main, row[main]),
                  style: TextStyle(
                    fontSize: AppFont.body,
                    fontWeight: FontWeight.w800,
                    color: (mainN ?? 0) < 0 ? p.danger : p.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ],
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: AppSpace.xs),
            // Har ko'rsatkich bo'linmaydi: son o'rtasidan yangi qatorga
            // o'tib ketmasin.
            Wrap(
              spacing: AppSpace.md,
              runSpacing: AppSpace.xxs,
              children: [
                for (final d in details)
                  Text(
                    d.replaceAll(' ', '\u00A0'),
                    style: TextStyle(fontSize: AppFont.caption, color: p.muted),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _LineChartBox extends StatelessWidget {
  const _LineChartBox({
    required this.rows,
    required this.dateKey,
    required this.valueKey,
  });

  final List<Map<String, Object?>> rows;
  final String dateKey;
  final String valueKey;

  String _shortLabel(Object? raw) {
    final s = raw?.toString() ?? '';
    final d = DateTime.tryParse(s);
    if (d == null) return s;
    if (RegExp(r'^\d{4}-\d{2}$').hasMatch(s)) {
      return '${d.month}.${d.year % 100}';
    }
    return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}';
  }

  String _compact(double v) {
    final a = v.abs();
    String short(double x) => x.toStringAsFixed(x == x.roundToDouble() ? 0 : 1);
    if (a >= 1e9) return '${short(v / 1e9)} mlrd';
    if (a >= 1e6) return '${short(v / 1e6)} mln';
    if (a >= 1e3) return '${(v / 1e3).toStringAsFixed(0)} ming';
    return v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = AppColors.green;
    final spots = <FlSpot>[
      for (var i = 0; i < rows.length; i++)
        FlSpot(i.toDouble(), (_asNum(rows[i][valueKey]) ?? 0).toDouble()),
    ];
    final maxY = spots.map((s) => s.y).fold<double>(0, math.max);
    final minY = spots.map((s) => s.y).fold<double>(0, math.min);
    final step = math.max(1, (rows.length / 6).ceil()).toDouble();
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Material(
      color: context.appPalette.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.sm,
          AppSpace.md,
          AppSpace.lg,
          AppSpace.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(
                left: AppSpace.sm,
                bottom: AppSpace.sm,
              ),
              child: Text(
                humanizeKey(valueKey),
                style: TextStyle(
                  fontSize: AppFont.bodyLarge,
                  fontWeight: FontWeight.w800,
                  color: context.appPalette.text,
                ),
              ),
            ),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  minY: minY,
                  maxY: maxY == minY ? minY + 1 : maxY * 1.1,
                  gridData: const FlGridData(drawVerticalLine: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(),
                    rightTitles: const AxisTitles(),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 64,
                        getTitlesWidget: (v, meta) {
                          if (v == meta.max || (v == meta.min && v != 0)) {
                            return const SizedBox.shrink();
                          }
                          return Text(_compact(v), style: labelStyle);
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        interval: step,
                        getTitlesWidget: (v, meta) {
                          final i = v.round();
                          if (i < 0 || i >= rows.length || v != i.toDouble()) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: AppSpace.xs),
                            child: Text(
                              _shortLabel(rows[i][dateKey]),
                              style: labelStyle,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => theme.colorScheme.inverseSurface,
                      getTooltipItems: (touched) => [
                        for (final t in touched)
                          LineTooltipItem(
                            '${formatStatValue(dateKey, rows[t.x.round()][dateKey])}\n'
                            '${formatStatValue(valueKey, rows[t.x.round()][valueKey])}',
                            TextStyle(
                              color: theme.colorScheme.onInverseSurface,
                            ),
                          ),
                      ],
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      preventCurveOverShooting: true,
                      color: color,
                      barWidth: 3,
                      dotData: FlDotData(show: rows.length <= 31),
                      belowBarData: BarAreaData(
                        show: true,
                        color: color.withValues(alpha: 0.12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RawText extends StatelessWidget {
  const _RawText(this.data);

  final Object? data;

  @override
  Widget build(BuildContext context) {
    String text;
    try {
      text = const JsonEncoder.withIndent('  ').convert(data);
    } catch (_) {
      text = data.toString();
    }
    return SelectableText(text, style: Theme.of(context).textTheme.bodySmall);
  }
}

/// Javob bo'shmi (null, bo'sh obyekt yoki ro'yxat).
bool isStatsEmpty(Object? data) =>
    data == null ||
    (data is Map && data.isEmpty) ||
    (data is List && data.isEmpty) ||
    (data is String && data.trim().isEmpty);
