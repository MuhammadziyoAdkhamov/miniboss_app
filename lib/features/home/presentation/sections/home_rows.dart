import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/ui.dart';
import '../../../buyurtma/data/order_repository.dart';
import '../../../buyurtma/domain/order_models.dart';
import '../../../ombor/data/fabric_repository.dart';
import '../../../ombor/domain/fabric_models.dart';
import '../../../xarajat/data/expense_repository.dart';
import '../../../xarajat/domain/expense_models.dart';

/// Bosh sahifa bloklari orasidagi bir xil masofa.
const double kHomeGap = AppSpace.xl;

/// Guruh ichidagi xato qatori: xabar va bosilsa qayta yuklash.
GroupRow homeErrorRow(BuildContext context, Object error, VoidCallback retry) =>
    GroupRow(
      icon: CupertinoIcons.exclamationmark_circle,
      iconColor: context.appPalette.danger,
      title: context.errorText(error),
      subtitle: context.l10n.retry,
      onTap: retry,
    );

/// Mato ombori: kg dagi jami qoldiq.
GroupRow fabricRow(BuildContext context, WidgetRef ref) {
  final l = context.l10n;
  final fabrics = ref.watch(fabricsProvider).value ?? const <Fabric>[];
  final kg = fabrics
      .where((f) => f.unit == 'kg')
      .fold<Decimal>(Decimal.zero, (a, f) => a + f.stock);
  return GroupRow(
    icon: CupertinoIcons.cube_box_fill,
    iconColor: AppColors.orange,
    title: l.warehouse,
    subtitle: l.inStock,
    value: fabrics.isEmpty ? null : '${fmtNum(kg)} ${l.kg}',
    onTap: () => context.go(Routes.fabric),
  );
}

/// Bugungi bozorlik (omborchi xarajatlari) jami.
GroupRow expensesRow(BuildContext context, WidgetRef ref) {
  final l = context.l10n;
  final list = ref.watch(expensesProvider(ExpensePeriod.day)).value;
  return GroupRow(
    icon: CupertinoIcons.cart_fill,
    iconColor: AppColors.red,
    title: l.purchases,
    subtitle: l.today,
    value: list == null ? null : somText(context, expenseTotal(list)),
    onTap: () => context.go(Routes.expenses),
  );
}

/// Zakazlar: faol soni belgi burchagida, muddati o'tgani qizil izohda.
GroupRow ordersRow(BuildContext context, WidgetRef ref) {
  final l = context.l10n;
  final today = tashkentToday();
  final orders = ref.watch(ordersProvider).value ?? const <Order>[];
  final active = orders
      .where(
        (o) =>
            o.status == OrderStatus.jarayonda || o.status == OrderStatus.yangi,
      )
      .toList();
  final overdue = active.where((o) => o.isOverdue(today)).length;
  return GroupRow(
    icon: CupertinoIcons.doc_text_fill,
    iconColor: AppColors.blue,
    title: l.orders,
    subtitle: overdue > 0 ? l.overdueOrders(overdue) : null,
    // Faol zakazlar soni — belgi burchagida qizil raqam.
    badge: active.length,
    valueColor: overdue > 0
        ? context.appPalette.danger
        : context.appPalette.text,
    onTap: () => context.go(Routes.orders),
  );
}

/// Blok sarlavhasi (GroupSection sarlavhasi bilan bir xil ko'rinish),
/// o'ng tomonda ixtiyoriy belgi.
class HomeHeading extends StatelessWidget {
  const HomeHeading(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpace.xs,
      0,
      AppSpace.xs,
      AppSpace.sm,
    ),
    child: Row(
      children: [
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFont.titleLarge,
              fontWeight: FontWeight.w700,
              color: context.appPalette.text,
            ),
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: AppSpace.sm),
          Flexible(child: trailing!),
        ],
      ],
    ),
  );
}
