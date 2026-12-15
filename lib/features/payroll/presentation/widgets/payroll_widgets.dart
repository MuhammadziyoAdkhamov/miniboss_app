import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/format/date.dart';
import '../../../../core/format/money.dart';
import '../../../../core/widgets/ios_kit.dart' show PrevNextBar;

/// Oy tanlash: ‹ Dekabr 2026 › (eski ilovadagidek iOS karta).
/// [card] false bo'lsa — kartasiz, forma maydoni ichida.
class MonthSwitcher extends StatelessWidget {
  const MonthSwitcher({
    super.key,
    required this.month,
    required this.onChanged,
    this.card = true,
  });

  /// Oyning 1-kuni.
  final DateTime month;
  final ValueChanged<DateTime> onChanged;
  final bool card;

  @override
  Widget build(BuildContext context) {
    final now = today();
    final isCurrent = month.year == now.year && month.month == now.month;
    void prev() => onChanged(DateTime(month.year, month.month - 1));
    void next() => onChanged(DateTime(month.year, month.month + 1));
    if (card) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: PrevNextBar(
          label: monthYear(month),
          onPrev: prev,
          onNext: isCurrent ? null : next,
        ),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(CupertinoIcons.chevron_left),
          onPressed: prev,
        ),
        SizedBox(
          width: 160,
          child: Text(
            monthYear(month),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          icon: const Icon(CupertinoIcons.chevron_right),
          onPressed: isCurrent ? null : next,
        ),
      ],
    );
  }
}

/// "Yorliq: qiymat" ustuni (kichik yorliq, qalin qiymat).
class MoneyCell extends StatelessWidget {
  const MoneyCell(this.label, this.value, {super.key, this.highlight = false});

  final String label;
  final int value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = value < 0
        ? theme.colorScheme.error
        : (highlight ? theme.colorScheme.onSurface : null);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Text(
          formatSum(value),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: color,
            fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

/// Bo'lim sarlavhasi (tafsilot sahifasida).
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 16, 6),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleSmall
          ?.copyWith(fontWeight: FontWeight.w700),
    ),
  );
}
