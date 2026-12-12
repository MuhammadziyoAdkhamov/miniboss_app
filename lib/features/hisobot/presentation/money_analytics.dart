import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/finance/currency_rate.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../moliya/data/cost_repository.dart';
import '../../moliya/data/finance_repository.dart';
import '../../moliya/data/profit_provider.dart';
import '../../ombor/data/fabric_repository.dart';
import '../../../core/theme/tokens.dart';

/// Bos analitikasi (pul): xomashyo (mato qoldig'i va qiymati), ombordagi
/// tayyor mahsulot qiymati va modellar bo'yicha foyda (Hisobotlar davri).
/// [branch] 0 — umumiy.
class MoneyAnalytics extends ConsumerWidget {
  const MoneyAnalytics({super.key, required this.branch});
  final int branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final stock = ref
        .watch(stockValueProvider(branch == 0 ? null : branch))
        .value;
    if (stock == null) return const SizedBox.shrink();
    final rate = ref.watch(usdRateProvider).value;
    final catalog = ref.watch(catalogProvider).value;
    // So'm — o'ng tomonda katta; dollar — nom ostida (uzun qiymat
    // kichrayib, o'qilmay qolmasin).
    String som(Decimal v) => somText(context, v.round());
    String? usd(Decimal? v) =>
        rate == null || v == null ? null : '${fmtNum(rate.toUsd(v))} \$';
    String? sub(List<String?> parts) {
      final t = parts
          .whereType<String>()
          .where((e) => e.isNotEmpty)
          .join(' · ');
      return t.isEmpty ? null : t;
    }

    // Xomashyo: mato qoldig'i × o'rtacha kg narxi (serverda hisoblangan).
    final fabricInfo = {
      for (final f in ref.watch(fabricsProvider).value ?? const []) f.id: f,
    };
    final fabricTotal = stock.fabricTotal;
    final fabricRows = <Widget>[
      for (final f in stock.fabrics)
        GroupRow(
          title: context.tr(fabricInfo[f.fabricId]?.name ?? '#${f.fabricId}'),
          subtitle: sub([
            '${fmtNum(f.stock)} ${fabricInfo[f.fabricId]?.unit ?? ''}'.trim(),
            usd(f.value),
          ]),
          value: f.value == null ? '—' : som(f.value!),
        ),
    ];

    // Tayyor mahsulot qiymati: qoldiq × 1 qism tannarxi.
    final Decimal? stockValue =
        stock.goodsTotal > Decimal.zero || stock.uncostedPieces > 0
        ? stock.goodsTotal
        : null;

    final report = ref
        .watch(profitReportProvider(branch == 0 ? null : branch))
        .value;
    final models = report == null
        ? const <MapEntry<int, dynamic>>[]
        : (report.byModel.entries.toList()
            ..sort((a, b) => b.value.profit.compareTo(a.value.profit)));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupSection(
          title: l.rawMaterials,
          children: [
            GroupRow(
              title: l.fabricValue,
              subtitle: usd(fabricTotal),
              value: som(fabricTotal),
              valueColor: AppColors.orange,
            ),
            ...fabricRows,
          ],
        ),
        if (stockValue != null) ...[
          const SizedBox(height: AppSpace.xl),
          GroupSection(
            children: [
              GroupRow(
                title: l.stockValue,
                subtitle: usd(stockValue),
                value: som(stockValue),
                valueColor: AppColors.indigo,
              ),
            ],
          ),
        ],
        if (models.isNotEmpty && catalog != null) ...[
          const SizedBox(height: AppSpace.xl),
          GroupSection(
            title: sub([l.modelProfitTitle, _periodLabel(context, ref)]),
            children: [
              for (final MapEntry(key: id, value: m) in models)
                GroupRow(
                  title: context.tr(catalog.model(id)),
                  subtitle: sub([
                    l.soldPcs(m.parts),
                    if (m.costKnown) usd(m.profit),
                  ]),
                  value: m.costKnown ? som(m.profit) : '—',
                  valueColor: m.profit < Decimal.zero ? p.danger : p.success,
                ),
            ],
          ),
        ],
      ],
    );
  }

  String _periodLabel(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return switch (ref.watch(financePeriodProvider)) {
      FinancePeriod.today => l.today,
      FinancePeriod.yesterday => l.yesterday,
      FinancePeriod.week => l.last7Days,
      FinancePeriod.month => l.thisMonth,
      FinancePeriod.year || FinancePeriod.specificDate => '',
    };
  }
}
