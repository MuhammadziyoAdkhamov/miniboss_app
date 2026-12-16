import 'package:flutter/material.dart';

import '../../../core/format/money.dart';
import '../../../theme/tokens.dart';
import 'stats_view.dart';

/// Bitta katta karta ta'rifi (TZ v2, 6-bo'lim).
class _CardDef {
  const _CardDef({
    required this.label,
    required this.keys,
    required this.related,
    this.money = true,
    this.profit = false,
  });

  final String label;

  /// Qiymat olinadigan kalitlar (birinchi topilgani).
  final List<String> keys;

  /// "Tafsilot" oynasida ko'rsatiladigan kalitlar (qism-satr bo'yicha).
  final List<String> related;
  final bool money;
  final bool profit;
}

const _cards = [
  _CardDef(
    label: 'Ishlab chiqarildi (dona)',
    keys: ['produced_qty', 'produced'],
    related: ['produced'],
    money: false,
  ),
  _CardDef(
    label: 'Sotildi (dona)',
    keys: ['sold_qty', 'sold'],
    related: ['sold'],
    money: false,
  ),
  _CardDef(
    label: "Tushum (so'm)",
    keys: ['revenue_uzs', 'revenue'],
    related: ['revenue'],
  ),
  _CardDef(
    label: 'Xomashyo xaridi',
    keys: ['raw_purchase_uzs', 'raw_purchase'],
    related: ['raw', 'purchase'],
  ),
  _CardDef(
    label: 'Xarajatlar',
    keys: ['expenses_uzs', 'expenses'],
    related: ['expense'],
  ),
  _CardDef(
    label: 'Ish haqi',
    keys: ['wages_uzs', 'wages'],
    related: ['wage', 'salary'],
  ),
  _CardDef(
    label: 'Sodda foyda',
    keys: ['simple_profit_uzs', 'simple_profit'],
    related: ['simple_profit', 'revenue', 'raw_purchase', 'expense'],
    profit: true,
  ),
  _CardDef(
    label: 'Sof foyda',
    keys: ['net_profit_uzs', 'net_profit'],
    related: ['net_profit', 'revenue', 'raw_purchase', 'expense', 'wage'],
    profit: true,
  ),
];

num? _num(Object? v) {
  if (v is num) return v;
  if (v is String) return num.tryParse(v.trim());
  return null;
}

/// Statistika "Umumiy" tabi: 8 ta katta ko'rsatkich kartasi, qolgan
/// kalitlar pastda umumiy ko'rinishda.
class OverviewCards extends StatelessWidget {
  const OverviewCards({super.key, required this.data});

  final Object? data;

  @override
  Widget build(BuildContext context) {
    final raw = data;
    if (raw is! Map) return StatsView(data: raw);
    final map = raw.map((k, v) => MapEntry(k.toString(), v));
    final used = {for (final c in _cards) ...c.keys};
    final rest = Map<String, Object?>.fromEntries(
      map.entries.where((e) => !used.contains(e.key)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 600 ? 4 : 2;
            const gap = AppSpace.sm;
            final w = (c.maxWidth - gap * (cols - 1)) / cols;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final d in _cards)
                  SizedBox(
                    width: w,
                    child: _MetricCard(def: d, map: map),
                  ),
              ],
            );
          },
        ),
        if (rest.isNotEmpty) ...[
          const SizedBox(height: AppSpace.lg),
          StatsView(data: rest),
        ],
      ],
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.def, required this.map});

  final _CardDef def;
  final Map<String, Object?> map;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    num? n;
    for (final k in def.keys) {
      n = _num(map[k]);
      if (n != null) break;
    }
    final text = n == null
        ? '—'
        : def.money
        ? formatSum(n.round())
        : groupDigits(n.round());
    Color? color;
    if (def.profit && n != null && n != 0) {
      color = n < 0 ? theme.colorScheme.error : Colors.green.shade700;
    }
    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: InkWell(
        onTap: () => _showDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                def.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: color ?? theme.colorScheme.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) {
    final entries = map.entries
        .where((e) => def.related.any((r) => e.key.contains(r)))
        .toList();
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            0,
            AppSpace.lg,
            AppSpace.lg,
          ),
          children: [
            Text('Tafsilot', style: Theme.of(ctx).textTheme.titleLarge),
            const SizedBox(height: AppSpace.xs),
            Text(def.label, style: Theme.of(ctx).textTheme.bodyMedium),
            const SizedBox(height: AppSpace.sm),
            if (entries.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpace.md),
                child: Text("Ma'lumot yo'q"),
              ),
            for (final e in entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(humanizeKey(e.key)),
                trailing: Text(
                  formatStatValue(e.key, e.value),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
