import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';

/// Dashboard qismlari: katta rangli karta, chiziqcha grafik, o'zgarish
/// belgisi, kichik ko'rsatkich kartasi. Bosh ekran va statistika bir xil
/// ko'rinsin.

/// Katta rangli karta (tushum, foyda): gradient fon, oq yozuv.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.unit,
    this.chips = const [],
    this.footer,
    this.onTap,
  });

  final String label;

  /// Asosiy son (birliksiz). Yuklanmagan bo'lsa "…".
  final String value;
  final String? unit;
  final Color color;
  final List<Widget> chips;
  final Widget? footer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final dark = Color.lerp(color, Colors.black, 0.45)!;
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.round),
      ),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [color, dark],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.lg + 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: AppFont.body,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: value),
                        if (unit != null)
                          TextSpan(
                            text: ' $unit',
                            style: TextStyle(
                              fontSize: AppFont.title,
                              fontWeight: FontWeight.w700,
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                      ],
                    ),
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: AppFont.hero,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1,
                      color: Colors.white,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                if (chips.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.sm),
                  Wrap(
                    spacing: AppSpace.sm,
                    runSpacing: AppSpace.sm,
                    children: chips,
                  ),
                ],
                if (footer != null) ...[
                  const SizedBox(height: AppSpace.md),
                  footer!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// [HeroCard] ichidagi shaffof belgi: "312 dona sotildi", "↑ 12% kechagiga".
class HeroChip extends StatelessWidget {
  const HeroChip(this.text, {super.key, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.18),
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: Colors.white),
          const SizedBox(width: AppSpace.xs),
        ],
        Text(
          text,
          style: const TextStyle(
            fontSize: AppFont.caption,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    ),
  );
}

/// O'zgarish foizi matni: "↑ 12%", "↓ 5%", "0%". Oldingi 0 bo'lsa `null`.
String? deltaText(num current, num previous) {
  if (previous == 0) return null;
  final pct = ((current - previous) / previous.abs() * 100).round();
  if (pct == 0) return '0%';
  return '${pct > 0 ? '↑' : '↓'} ${pct.abs()}%';
}

/// Kunlik qiymatlar chiziqchasi: o'qsiz, oxirgi nuqta belgilangan.
/// [labels] — nuqtalar ostidagi qisqa yozuvlar (kun nomi).
class Sparkline extends StatelessWidget {
  const Sparkline({
    super.key,
    required this.values,
    this.labels = const [],
    this.color = Colors.white,
    this.height = 52,
  });

  final List<num> values;
  final List<String> labels;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) {
    if (values.length < 2) return SizedBox(height: height);
    final maxY = values.fold<num>(0, (a, b) => b > a ? b : a).toDouble();
    final spots = [
      for (var i = 0; i < values.length; i++)
        FlSpot(i.toDouble(), values[i].toDouble()),
    ];
    return Column(
      children: [
        SizedBox(
          height: height,
          child: LineChart(
            LineChartData(
              minY: 0,
              maxY: maxY <= 0 ? 1 : maxY * 1.1,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              titlesData: const FlTitlesData(show: false),
              lineTouchData: const LineTouchData(enabled: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  preventCurveOverShooting: true,
                  color: color,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  belowBarData: BarAreaData(
                    show: true,
                    color: color.withValues(alpha: 0.14),
                  ),
                  dotData: FlDotData(
                    checkToShowDot: (s, _) => s.x == spots.last.x,
                    getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                      radius: 4.5,
                      color: Colors.white,
                      strokeWidth: 2,
                      strokeColor: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (labels.isNotEmpty) ...[
          const SizedBox(height: AppSpace.xs),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final l in labels)
                Text(
                  l,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color.withValues(alpha: 0.75),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Kichik ko'rsatkich kartasi: yorliq, katta son + birlik, ostida izoh.
class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.label,
    required this.value,
    this.unit,
    this.note,
    this.noteColor,
    this.valueColor,
    this.badge,
    this.footer,
    this.onTap,
  });

  final String label;
  final String value;
  final String? unit;
  final String? note;
  final Color? noteColor;
  final Color? valueColor;

  /// Yorliq yonida kichik belgi ("hozir").
  final String? badge;
  final Widget? footer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Material(
      color: p.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.lg - 2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: AppFont.caption,
                        fontWeight: FontWeight.w600,
                        color: p.muted,
                      ),
                    ),
                  ),
                  if (badge != null) SmallBadge(badge!),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: value),
                      if (unit != null)
                        TextSpan(
                          text: ' $unit',
                          style: TextStyle(
                            fontSize: AppFont.caption,
                            fontWeight: FontWeight.w700,
                            color: p.muted,
                          ),
                        ),
                    ],
                  ),
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: AppFont.headlineLarge,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: valueColor ?? p.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (note != null) ...[
                const SizedBox(height: AppSpace.xxs),
                Text(
                  note!,
                  style: TextStyle(
                    fontSize: AppFont.caption,
                    fontWeight: FontWeight.w700,
                    color: noteColor ?? p.muted,
                  ),
                ),
              ],
              if (footer != null) ...[
                const SizedBox(height: AppSpace.md),
                footer!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Kichik kulrang belgi: "hozir".
class SmallBadge extends StatelessWidget {
  const SmallBadge(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: p.fill,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: p.muted,
        ),
      ),
    );
  }
}

/// Bo'lim sarlavhasi: katta qalin yozuv, o'ngda ixtiyoriy havola.
class DashHeader extends StatelessWidget {
  const DashHeader(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(2, AppSpace.xl, 2, AppSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w800,
                color: p.text,
              ),
            ),
          ),
          if (action != null)
            GestureDetector(
              onTap: onAction,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.only(left: AppSpace.md),
                child: Text(
                  '$action ›',
                  style: TextStyle(
                    fontSize: AppFont.caption,
                    fontWeight: FontWeight.w600,
                    color: p.accent,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ikki ustunli to'r: qatordagi kartalar bir xil balandlikda.
class TwoColumns extends StatelessWidget {
  const TwoColumns({super.key, required this.children, this.columns = 2});

  final List<Widget> children;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpace.md));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < columns; j++) ...[
                if (j > 0) const SizedBox(width: AppSpace.md),
                Expanded(
                  child: i + j < children.length
                      ? children[i + j]
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}
