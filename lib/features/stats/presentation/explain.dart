import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/format/money.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';

/// "Bu son nima va qanday chiqdi": ⓘ bosilganda pastdan ochiladigan izoh.
class Explain {
  const Explain({
    required this.title,
    required this.meaning,
    required this.formula,
    this.withNumbers,
    this.source,
  });

  final String title;

  /// Oddiy so'z bilan: bu son nimani bildiradi.
  final String meaning;

  /// Formula so'z bilan.
  final String formula;

  /// Formula shu ekrandagi haqiqiy sonlar bilan.
  final String? withNumbers;

  /// Qaysi ro'yxatdan yig'ilgan.
  final String? source;
}

/// Foiz: [part] × 100 ÷ [base]; bo'luvchi 0 bo'lsa "—".
String pctText(num part, num base) =>
    base == 0 ? '—' : '${(part * 100 / base).toStringAsFixed(1)} %';

/// So'm, guruhlangan.
String som(num v) => formatSum(v.round());

/// Marja: foyda sotuv narxining necha foizi.
Explain marginExplain(num profit, num revenue) => Explain(
  title: 'Marja',
  meaning:
      "Sotgan pulingizning necha foizi sof foyda bo'lib qoldi. Masalan 33 % — "
      "har 100 so'mlik sotuvdan 33 so'm foyda.",
  formula: 'Marja = Sof foyda ÷ Tushum × 100',
  withNumbers:
      'Marja = ${som(profit)} ÷ ${som(revenue)} × 100 = '
      '${pctText(profit, revenue)}',
  source: 'Sof foyda va tushum — shu davrdagi faol sotuvlardan.',
);

/// Ustama: tannarx ustiga necha foiz qo'yib sotildi.
Explain markupExplain(num profit, num cost) => Explain(
  title: 'Ustama',
  meaning:
      "Tannarx ustiga necha foiz qo'shib sotdingiz. Masalan 50 % — 100 so'mga "
      "tushgan mahsulotni 150 so'mga sotgansiz.",
  formula: 'Ustama = Sof foyda ÷ Tannarx × 100',
  withNumbers:
      'Ustama = ${som(profit)} ÷ ${som(cost)} × 100 = ${pctText(profit, cost)}',
  source: 'Tannarx — sotilgan har bir donaning tannarxi yig\'indisi.',
);

/// Kichik ⓘ tugma: bosilsa [explain] ochiladi.
class InfoIcon extends StatelessWidget {
  const InfoIcon(this.explain, {super.key, this.size = 20, this.color});

  final Explain explain;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Izoh',
    visualDensity: VisualDensity.compact,
    padding: EdgeInsets.zero,
    constraints: BoxConstraints.tightFor(width: size + 16, height: size + 16),
    icon: Icon(
      CupertinoIcons.info_circle,
      size: size,
      color: color ?? context.appPalette.muted,
    ),
    onPressed: () => showExplain(context, explain),
  );
}

Future<void> showExplain(
  BuildContext context,
  Explain e,
) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  useSafeArea: true,
  isScrollControlled: true,
  builder: (ctx) {
    final p = ctx.appPalette;
    Widget box(String label, String text, {bool strong = false}) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: AppFont.caption, color: p.muted),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: strong
                  ? p.success.withValues(alpha: 0.10)
                  : p.outline.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 18,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
                color: p.text,
              ),
            ),
          ),
        ],
      ),
    );
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              e.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            Text(e.meaning, style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 16),
            box('Formula', e.formula),
            if (e.withNumbers != null)
              box('Sizning sonlaringiz bilan', e.withNumbers!, strong: true),
            if (e.source != null) box('Qayerdan olingan', e.source!),
          ],
        ),
      ),
    );
  },
);
