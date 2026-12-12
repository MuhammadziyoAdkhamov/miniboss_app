import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/catalog_repository.dart';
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
    final grouped = <(int, int?), int>{};
    for (final s in stock) {
      grouped.update(
        (s.modelId, s.colorId),
        (v) => v + s.quantity,
        ifAbsent: () => s.quantity,
      );
    }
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
            else if (grouped.isEmpty)
              GroupRow(
                icon: CupertinoIcons.tray,
                iconColor: AppColors.gray,
                title: l.stockEmpty,
              ),
            for (final MapEntry(key: (model, color), value: qty)
                in grouped.entries)
              GroupRow(
                title: catalog == null ? '' : context.tr(catalog.model(model)),
                subtitle: catalog == null || color == null
                    ? null
                    : context.tr(catalog.color(color)),
                value: l.pcsShort(qty),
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
