import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';

/// Hisob qatori: chapda nom, o'ngda summa (raqamlar ustma-ust tekis turadi).
/// `big` — jami va qoldiq kabi asosiy son: kattaroq, bir qarashda ko'rinadi.
/// Summa joy yetmasa kichrayadi, nom esa so'z o'rtasidan bo'linmaydi.
class AmountLine extends StatelessWidget {
  const AmountLine({
    super.key,
    required this.label,
    required this.value,
    this.color,
    this.big = false,
  });

  final String label;

  /// Tayyor matn (masalan, `somText(context, x)`).
  final String value;
  final Color? color;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      // Summa o'z kengligini oladi (ko'pi bilan qatorning 55%), nom — qolganini.
      // Shu tufayli summa doim o'ng chetda, kichik son nomni siqmaydi.
      child: LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: big ? AppFont.bodyLarge : AppFont.body,
                  fontWeight: big ? FontWeight.w600 : FontWeight.w400,
                  color: big ? p.text : p.muted,
                ),
              ),
            ),
            const SizedBox(width: AppSpace.sm),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth * 0.55),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: big ? AppFont.headline : AppFont.title,
                    fontWeight: FontWeight.w700,
                    color: color ?? p.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
