import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/catalog_repository.dart';
import '../../../../core/models/catalog.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/ui.dart';
import '../../../sotuv/data/sale_repository.dart';
import '../../../sotuv/domain/sale_models.dart';
import 'home_rows.dart';

/// Sotuvchi: tepada katta "Sotuv yozish", keyin tayyor mahsulot qoldig'i
/// (model va rang kesimida), pastda kunlik bo'limlar.
class SellerSection extends ConsumerWidget {
  const SellerSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider).value;
    final stockAsync = ref.watch(stockProvider);
    final stock = stockAsync.value ?? const <StockRow>[];
    // Komplektda (qismlar yig'indisi emas) — bos ekranidagi son bilan bir xil.
    final lines = readyStockLines(stock);
    final today = tashkentToday();
    final soldToday = saleSetCount(
      (ref.watch(salesProvider).value ?? const <SaleRecord>[]).where(
        (s) => s.date == today,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kHomeGap,
      children: [
        BigAction(
          title: l.newSale,
          icon: CupertinoIcons.bag_badge_plus,
          onTap: () => context.go(Routes.sale),
        ),
        GroupSection(
          title: l.readyStock,
          children: [
            if (!stockAsync.hasValue)
              stockAsync.hasError
                  ? homeErrorRow(
                      context,
                      stockAsync.error!,
                      () => ref.invalidate(stockProvider),
                    )
                  : GroupRow(title: l.loading)
            else if (lines.isEmpty)
              GroupRow(
                icon: CupertinoIcons.tray,
                iconColor: AppColors.gray,
                title: l.stockEmpty,
              ),
            for (final line in lines)
              GroupRow(
                title: catalog == null
                    ? ''
                    : context.tr(catalog.model(line.model)),
                subtitle: catalog == null
                    ? null
                    : _lineNote(context, catalog, line.color, line.type),
                value: l.pcsShort(line.quantity),
              ),
          ],
        ),
        GroupSection(
          children: [
            GroupRow(
              icon: CupertinoIcons.calendar_today,
              iconColor: AppColors.red,
              title: l.todayGiven,
              value: l.pcsShort(soldToday),
              onTap: () => context.go(Routes.sales),
            ),
            ordersRow(context, ref),
            GroupRow(
              icon: CupertinoIcons.person_3_fill,
              iconColor: AppColors.indigo,
              title: l.customers,
              onTap: () => context.push(Routes.customers),
            ),
          ],
        ),
        GroupSection(
          children: [
            GroupRow(
              icon: CupertinoIcons.creditcard_fill,
              iconColor: AppColors.green,
              title: l.mySalary,
              onTap: () => context.go(Routes.mySalary),
            ),
          ],
        ),
      ],
    );
  }
}

/// "Qora · Shim" — rang va (juftlashmagan bo'lsa) qism nomi.
String? _lineNote(BuildContext context, Catalog c, int? color, int? type) {
  final parts = [
    if (color != null) c.color(color),
    if (type != null) c.type(type),
  ];
  return parts.isEmpty ? null : parts.map(context.tr).join(' · ');
}
