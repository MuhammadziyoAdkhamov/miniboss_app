import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/theme/app_colors.dart';

/// Ustunli grafik (Hisobotlar va Tahlil uchun bitta ko'rinish).
/// Ustunlar joyga qarab torayadi, hech qachon toshib ketmaydi. Ostidagi
/// yozuvlar sig'masa, har N-ustunga qo'yiladi (oxirgisi doim ko'rinadi),
/// lekin AppFont.caption dan kichraymaydi.
class PeriodBars extends StatelessWidget {
  const PeriodBars({
    super.key,
    required this.labels,
    required this.values,
    required this.color,
    this.strong,
    this.onTap,
  }) : assert(labels.length == values.length);

  /// Har ustun ostidagi yozuv (kun yoki oy raqami).
  final List<String> labels;
  final List<int> values;
  final Color color;

  /// To'liq rangli ustunlar (qolganlari och). null — hammasi to'liq rangda.
  final bool Function(int i)? strong;

  /// Ustun bosilganda.
  final ValueChanged<int>? onTap;

  /// Grafikning umumiy balandligi (ustunlar + yozuvlar).
  static const double _height = 170;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final n = values.length;
    final max = values.fold<int>(1, (a, b) => b > a ? b : a);
    final scaler = MediaQuery.textScalerOf(context);
    final fontPx = scaler.scale(AppFont.caption);
    final labelStyle = TextStyle(fontSize: AppFont.caption, color: p.muted);
    return SizedBox(
      height: _height,
      child: LayoutBuilder(
        builder: (context, box) {
          final barW = box.maxWidth / math.max(n, 1);
          // Ikki xonali raqam taxminan 1.6 shrift kengligini oladi.
          final every = math.max(1, (fontPx * 1.6 / barW).ceil());
          bool labeled(int i) => (n - 1 - i) % every == 0;
          final gap = barW > AppSpace.lg ? AppSpace.xs : AppSpace.xxs;
          final labelH = fontPx * 1.4;
          final barsH = box.maxHeight - AppSpace.sm - labelH;
          return Column(
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < n; i++)
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onTap == null ? null : () => onTap!(i),
                          child: Padding(
                            padding: EdgeInsets.symmetric(horizontal: gap / 2),
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Container(
                                height: values[i] == 0
                                    // Bo'sh kun ham ko'rinsin: ingichka chiziq.
                                    ? AppSpace.xs
                                    // Eng kichik son ham bo'sh kundan aniq
                                    // baland bo'lsin.
                                    : math.max(
                                        AppSpace.md,
                                        barsH * values[i] / max,
                                      ),
                                decoration: BoxDecoration(
                                  color: strong == null || strong!(i)
                                      ? color
                                      : color.withValues(
                                          alpha: values[i] == 0 ? 0.25 : 0.45,
                                        ),
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.xs,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              SizedBox(
                height: labelH,
                child: Row(
                  children: [
                    for (var i = 0; i < n; i++)
                      Expanded(
                        child: labeled(i)
                            // Yozuv qo'shni (yozuvsiz) ustunlar ustiga
                            // chiqishi mumkin: o'rtada turadi.
                            ? OverflowBox(
                                maxWidth: barW * every,
                                child: Text(
                                  labels[i],
                                  maxLines: 1,
                                  softWrap: false,
                                  textAlign: TextAlign.center,
                                  style: labelStyle,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
