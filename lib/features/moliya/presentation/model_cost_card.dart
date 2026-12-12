import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/finance/currency_rate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../sotuv/data/sale_repository.dart';
import '../data/cost_repository.dart';
import '../../../core/theme/tokens.dart';

/// Model kartasi (faqat bos): 1 dona mahsulot (komplekt) tannarxi avtomatik —
/// mato + ish haqi (+ umumiy xarajat ma'lumot uchun), so'm va $ da, oxirgi
/// sotuv narxi bilan foyda.
class ModelCostCard extends ConsumerWidget {
  const ModelCostCard({super.key, required this.modelId});
  final int modelId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final rate = ref.watch(usdRateProvider).value;
    final sales = ref.watch(salesProvider).value ?? const [];
    return AsyncValueView(
      value: ref.watch(modelCostsProvider),
      onRetry: () => ref.invalidate(modelCostsProvider),
      builder: (costs) {
        final c = costs?[modelId];
        if (c == null || c.setCost == null) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
            child: Text(
              l.costNotReady,
              style: TextStyle(fontSize: AppFont.caption, color: p.muted),
            ),
          );
        }
        final parts = Decimal.fromInt(c.partCount);
        final material = c.material! * parts;
        final labor = c.setLabor;
        final extra = c.extraService;
        // Umumiy xarajat — faqat ma'lumot uchun (tannarxga kirmaydi: u
        // foydadan davr xarajati bo'lib bir marta ayriladi).
        final over = c.overheadPerPart == null
            ? null
            : c.overheadPerPart! * parts;
        final total = c.setCost!;
        String money(Decimal v) {
          final som = somText(context, v.round());
          return rate == null ? som : '$som · ${fmtNum(rate.toUsd(v))} \$';
        }

        // Oxirgi narxli sotuv: komplekt narxi = shu kun shu mijozga sotilgan
        // qismlar narxi yig'indisi (qism bo'yicha bir donadan).
        final priced =
            sales.where((s) => s.modelId == modelId && s.price != null).toList()
              ..sort((a, b) => b.date.compareTo(a.date));
        Decimal? setPrice;
        if (priced.isNotEmpty) {
          final last = priced.first;
          final byType = <int, Decimal>{
            for (final s in priced.reversed)
              if (s.date == last.date && s.customerId == last.customerId)
                s.typeId: s.price!,
          };
          if (byType.length == c.partCount) {
            setPrice = byType.values.fold<Decimal>(
              Decimal.zero,
              (a, b) => a + b,
            );
          }
        }
        final profit = setPrice == null ? null : setPrice - total;

        return GroupSection(
          children: [
            GroupRow(
              title: l.materialPerPiece,
              subtitle: c.materialFromStandard ? l.estimated : null,
              value: money(material),
            ),
            GroupRow(title: l.laborPerPiece, value: money(labor)),
            if (extra > Decimal.zero)
              GroupRow(
                title: c.extraServiceName?.isNotEmpty == true
                    ? context.tr(c.extraServiceName!)
                    : l.extraService,
                value: money(extra),
              ),
            GroupRow(
              title: l.setCostPrice(c.partCount),
              value: money(total),
              valueColor: p.accent,
            ),
            if (setPrice != null && profit != null)
              GroupRow(
                title: l.profit,
                subtitle: somText(context, setPrice.round()),
                value:
                    '${money(profit)}'
                    '${setPrice == Decimal.zero ? '' : ' (${(profit * Decimal.fromInt(100) / setPrice).toDecimal(scaleOnInfinitePrecision: 0)}%)'}',
                valueColor: profit < Decimal.zero ? p.danger : p.success,
              ),
            if (over != null)
              GroupRow(
                title: l.overheadPerPiece,
                subtitle: l.overheadInfoHint,
                value: money(over),
              ),
          ],
        );
      },
    );
  }
}
