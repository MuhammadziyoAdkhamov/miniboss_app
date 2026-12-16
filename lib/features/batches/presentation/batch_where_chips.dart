import 'package:flutter/material.dart';

import '../../../core/domain/stage.dart';
import '../../../core/format/money.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart';
import '../../../theme/tokens.dart';
import '../domain/batch.dart';

/// Bitta "hozir qayerda" bo'lagi: nomi va shu joydagi dona.
class WherePart {
  const WherePart(this.label, this.qty, this.color);

  final String label;

  /// null: dona noma'lum (masalan, bichuv hali tugamagan).
  final int? qty;
  final Color color;
}

/// Ish hozir qayerda turganini hisoblaydi (TZ v2, 5-bo'lim).
///
/// Formula:
/// - Har bosqich uchun hozir turgan dona = `StageState.waiting` (oldingi
///   bosqichdan o'tgan, lekin shu bosqichda hali bajarilmagan dona).
///   O'chirilgan bosqichda `waiting` = null, u ko'rsatilmaydi.
/// - Bichuv: bichilgan dona keyingi bosqichning `waiting`iga o'tadi; shuning
///   uchun bichuvda faqat `waiting` > 0 bo'lsa son chiqadi. Bichilgan dona
///   hali yozilmagan bo'lsa (cutQty yo'q yoki 0), "Bichuv" sonsiz chiqadi.
/// - Omborda: tannarx ma'lumoti bo'lsa `cost.availableQty` (sotilmagan
///   tayyor mahsulot), aks holda Upakovkada bajarilgan dona (`done`).
/// Faqat noldan katta joylar qaytariladi.
List<WherePart> batchWhereParts(BatchDetail b) {
  final parts = <WherePart>[];
  for (final s in Stage.values) {
    final st = b.stateOf(s);
    final waiting = st?.waiting ?? 0;
    if (waiting > 0) {
      parts.add(WherePart(s.title, waiting, s.color));
    } else if (s == Stage.bichuv && (b.cutQty ?? 0) == 0 && !b.isDone) {
      parts.add(WherePart(s.title, null, s.color));
    }
  }
  final stock = b.cost?.availableQty ?? b.stateOf(Stage.upakovka)?.done ?? 0;
  if (stock > 0) parts.add(WherePart('Omborda', stock, AppColors.green));
  return parts;
}

/// "Bichuv 60 · Tikuv 200 · Omborda 300" ko'rinishidagi kichik chiplar.
class BatchWhereChips extends StatelessWidget {
  const BatchWhereChips({super.key, required this.batch});

  final BatchDetail batch;

  @override
  Widget build(BuildContext context) {
    final parts = batchWhereParts(batch);
    if (parts.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [for (final p in parts) _WhereChip(part: p)],
    );
  }
}

class _WhereChip extends StatelessWidget {
  const _WhereChip({required this.part});

  final WherePart part;

  @override
  Widget build(BuildContext context) {
    final text = part.qty == null
        ? part.label
        : '${part.label} ${groupDigits(part.qty!)}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: part.color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: context.inkOf(part.color),
          fontSize: AppFont.label,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
