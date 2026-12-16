import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/format/date.dart';
import '../../../../core/format/money.dart';
import '../../../../core/widgets/ios_kit.dart' show PrevNextBar, ValueLine;
import '../../../../theme/app_colors.dart';
import '../../../../theme/tokens.dart';
import '../../domain/pay_half.dart';
import '../../payroll_strings.dart';

/// Oy tanlash: ‹ Dekabr 2026 ›. O'rtasi bosilsa istalgan oy tanlanadi.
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
    final bar = Stack(
      children: [
        PrevNextBar(
          label: monthYear(month),
          prevTooltip: 'Oldingi oy',
          nextTooltip: 'Keyingi oy',
          onPrev: () => onChanged(DateTime(month.year, month.month - 1)),
          onNext: isCurrent
              ? null
              : () => onChanged(DateTime(month.year, month.month + 1)),
        ),
        // Strelkalar orasi: oylar ro'yxati.
        Positioned.fill(
          left: 60,
          right: 60,
          child: Semantics(
            button: true,
            label: '${PayrollStrings.pickMonth}: ${monthYear(month)}',
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppRadius.md),
                onTap: () async {
                  final m = await _pickMonth(context, month);
                  if (m != null) onChanged(m);
                },
              ),
            ),
          ),
        ),
      ],
    );
    if (!card) return bar;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.sm,
        AppSpace.lg,
        AppSpace.sm,
      ),
      child: bar,
    );
  }
}

Future<DateTime?> _pickMonth(BuildContext context, DateTime selected) =>
    showModalBottomSheet<DateTime>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _MonthSheet(selected: selected),
    );

/// Yil va uning 12 oyi. Kelajakdagi oylar bosilmaydi.
class _MonthSheet extends StatefulWidget {
  const _MonthSheet({required this.selected});

  final DateTime selected;

  @override
  State<_MonthSheet> createState() => _MonthSheetState();
}

class _MonthSheetState extends State<_MonthSheet> {
  late int _year = widget.selected.year;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final now = today();
    Widget cell(int m) {
      final date = DateTime(_year, m);
      final enabled = !date.isAfter(now);
      final selected = date == widget.selected;
      final name = monthName(m);
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.xs),
          child: Material(
            color: selected ? p.accent : p.surface,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadius.md),
              onTap: enabled ? () => Navigator.pop(context, date) : null,
              child: SizedBox(
                height: 60,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${name[0].toUpperCase()}${name.substring(1)}',
                      style: TextStyle(
                        fontSize: AppFont.bodyLarge,
                        fontWeight: FontWeight.w600,
                        color: selected
                            ? p.onAccent
                            : (enabled ? p.text : p.chevron),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.md,
          0,
          AppSpace.md,
          AppSpace.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpace.xs),
              child: PrevNextBar(
                label: '$_year',
                onPrev: () => setState(() => _year--),
                onNext: _year >= now.year
                    ? null
                    : () => setState(() => _year++),
              ),
            ),
            for (var m = 1; m <= 12; m += 3)
              Row(children: [cell(m), cell(m + 1), cell(m + 2)]),
          ],
        ),
      ),
    );
  }
}

/// 1–15 | 16–31 | Butun oy.
class HalfSwitcher extends StatelessWidget {
  const HalfSwitcher({
    super.key,
    required this.month,
    required this.value,
    required this.onChanged,
    this.withFull = true,
  });

  final DateTime month;
  final PayHalf value;
  final ValueChanged<PayHalf> onChanged;

  /// Formada "Butun oy" kerak emas.
  final bool withFull;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: CupertinoSlidingSegmentedControl<PayHalf>(
      groupValue: value,
      children: {
        for (final h in PayHalf.values)
          if (withFull || h != PayHalf.full)
            h: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: kMinTap),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    h.label(month),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: AppFont.bodyLarge,
                      fontWeight: h == value
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: context.appPalette.text,
                    ),
                  ),
                ),
              ),
            ),
      },
      onValueChanged: (v) {
        if (v != null) onChanged(v);
      },
    ),
  );
}

/// Hisob qatorlari: qolgan + ishladi − avans − berildi = natija.
/// Nol qatorlar chiqmaydi.
class PayLines extends StatelessWidget {
  const PayLines({
    super.key,
    required this.view,
    required this.half,
    this.onEarnedTap,
    this.resultLabel,
  });

  final PayView view;
  final PayHalf half;

  /// Berilsa, "Ishladi" summasi bosiladi (Tafsilot).
  final VoidCallback? onEarnedTap;

  /// Berilmasa: "Berish kerak" yoki "Hodim qarzi".
  final String? resultLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final r = view.row;
    String signed(int v) => v < 0 ? '− ${formatSum(-v)}' : '+ ${formatSum(v)}';
    final minus = [
      (PayrollStrings.advances, r.advancesUzs),
      (PayrollStrings.paid, r.paidUzs),
      (PayrollStrings.laterPaid, view.laterPaid),
    ].where((e) => e.$2 != 0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.openingUzs != 0)
          ValueLine(
            half == PayHalf.second
                ? PayrollStrings.openingHalf
                : PayrollStrings.opening,
            signed(r.openingUzs),
            color: r.openingUzs < 0 ? p.danger : null,
          ),
        ValueLine(
          PayrollStrings.earned,
          signed(r.earnedUzs),
          onTap: r.earnedUzs == 0 ? null : onEarnedTap,
        ),
        for (final (label, v) in minus) ValueLine(label, signed(-v)),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpace.sm),
          child: Divider(height: 1),
        ),
        ValueLine(
          resultLabel ??
              (view.left < 0 ? PayrollStrings.debt : PayrollStrings.toPay),
          formatSum(resultLabel == null ? view.left.abs() : view.left),
          strong: true,
          color: view.left < 0 ? p.danger : null,
        ),
      ],
    );
  }
}
