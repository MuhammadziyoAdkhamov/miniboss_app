import 'dart:convert';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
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
    if (n != null && !_isIdKey(key)) {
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
        if (!_isIdKey(e.key)) scalars.add(e);
      } else {
        nested.add(e);
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (scalars.isNotEmpty) _CardGrid(entries: scalars),
        for (final e in nested) ...[
          const SizedBox(height: AppSpace.lg),
          _SectionTitle(e.key),
          const SizedBox(height: AppSpace.sm),
          _safe(
            () => _node(context, e.value, depth: depth + 1, key: e.key),
            e.value,
          ),
        ],
      ],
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
    final style = Theme.of(context).textTheme.titleMedium;
    if (stage == null) return Text(humanizeKey(keyName), style: style);
    return Row(
      children: [
        StageBadge(stage, size: 24),
        const SizedBox(width: AppSpace.sm),
        Text(stage.title, style: style?.copyWith(color: stage.color)),
      ],
    );
  }
}

class _CardGrid extends StatelessWidget {
  const _CardGrid({required this.entries});

  final List<MapEntry<String, Object?>> entries;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 600 ? 3 : (c.maxWidth >= 300 ? 2 : 1);
        const gap = AppSpace.sm;
        final w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final e in entries)
              SizedBox(
                width: w,
                child: _StatCard(keyName: e.key, value: e.value),
              ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.keyName, required this.value});

  final String keyName;
  final Object? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stage = Stage.tryParse(keyName);
    final n = _asNum(value);
    final negative = n != null && n < 0 && keyName.endsWith('_uzs');
    final caption = keyName == 'simple_profit_uzs'
        ? StatsStrings.simpleProfitCaption
        : null;
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        side: stage == null
            ? BorderSide.none
            : BorderSide(color: stage.color.withValues(alpha: 0.6)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (stage != null) ...[
                  StageBadge(stage, size: 20),
                  const SizedBox(width: AppSpace.xs),
                ],
                Expanded(
                  child: Text(
                    humanizeKey(keyName),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                formatStatValue(keyName, value),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: negative ? theme.colorScheme.error : null,
                ),
              ),
            ),
            if (caption != null)
              Text(
                caption,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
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
        style: Theme.of(context).textTheme.bodyMedium,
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
    // Ichki obyektli ustunlarni ham matn qilib ko'rsatamiz; id ustunlarini
    // yashiramiz (nomi bor bo'lsa).
    final visible = columns
        .where((c) => !(c == 'id' && columns.length > 1))
        .toList();

    String? dateKey;
    for (final c in visible) {
      if (_isDateKey(c)) {
        dateKey = c;
        break;
      }
    }
    final numericKeys = visible
        .where(
          (c) =>
              c != dateKey &&
              !_isIdKey(c) &&
              rows.every((r) => r[c] == null || _asNum(r[c]) != null),
        )
        .where((c) => rows.any((r) => _asNum(r[c]) != null))
        .toList();
    String? chartKey;
    if (dateKey != null && numericKeys.isNotEmpty && rows.length >= 2) {
      chartKey = numericKeys.firstWhere(
        (k) => k.endsWith('_uzs') || k.contains('qty'),
        orElse: () => numericKeys.first,
      );
    }

    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (chartKey != null) ...[
          _safe(
            () => _LineChartBox(
              rows: rows,
              dateKey: dateKey!,
              valueKey: chartKey!,
            ),
            null,
          ),
          const SizedBox(height: AppSpace.md),
        ],
        Card(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingTextStyle: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              columnSpacing: AppSpace.xl,
              columns: [
                for (final c in visible)
                  DataColumn(
                    label: Text(humanizeKey(c)),
                    numeric: numericKeys.contains(c),
                  ),
              ],
              rows: [
                for (final r in rows)
                  DataRow(
                    cells: [
                      for (final c in visible)
                        DataCell(_Cell(keyName: c, value: r[c])),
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

class _Cell extends StatelessWidget {
  const _Cell({required this.keyName, required this.value});

  final String keyName;
  final Object? value;

  @override
  Widget build(BuildContext context) {
    final v = value;
    final stage = v is String ? Stage.tryParse(v) : null;
    if (stage != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StageBadge(stage, size: 20),
          const SizedBox(width: AppSpace.xs),
          Text(stage.title, style: TextStyle(color: stage.color)),
        ],
      );
    }
    final text = _isScalar(v) ? formatStatValue(keyName, v) : jsonEncode(v);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260),
      child: Text(text, maxLines: 2, overflow: TextOverflow.ellipsis),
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
    if (a >= 1e9) return '${(v / 1e9).toStringAsFixed(1)} mlrd';
    if (a >= 1e6) return '${(v / 1e6).toStringAsFixed(1)} mln';
    if (a >= 1e3) return '${(v / 1e3).toStringAsFixed(0)} ming';
    return v.toStringAsFixed(v == v.roundToDouble() ? 0 : 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.primary;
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
    return Card(
      margin: EdgeInsets.zero,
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
                style: theme.textTheme.titleSmall,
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
                        reservedSize: 52,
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
