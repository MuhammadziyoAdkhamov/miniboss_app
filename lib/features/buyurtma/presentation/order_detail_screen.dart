import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../catalog/presentation/model_photo.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/order_repository.dart';
import '../domain/order_models.dart';
import 'orders_screen.dart';
import '../../../core/theme/tokens.dart';

class OrderDetailScreen extends ConsumerWidget {
  const OrderDetailScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(authProvider);
    final canManage = state is AuthLoggedIn && state.user.role.managesOrders;
    final order = ref.watch(orderProvider(id));
    final catalog = ref.watch(catalogProvider).value;
    final chain = ref.watch(stockChainProvider).value;

    return AppShell(
      title: order.hasValue
          ? context.tr(catalog?.model(order.requireValue.modelId) ?? l.orders)
          : l.orders,
      activePath: Routes.orders,
      child: AsyncValueView(
        value: order,
        onRetry: () => ref.invalidate(orderProvider(id)),
        builder: (o) => PageList(
          children: [
            ModelPhoto(modelId: o.modelId, height: 180),
            SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Pill(
                        orderStatusLabel(l, o.status),
                        color: orderStatusColor(context, o.status),
                      ),
                      if (o.isOverdue(tashkentToday())) ...[
                        const SizedBox(width: AppSpace.sm),
                        Pill(
                          l.overdue,
                          color: context.appPalette.danger,
                          icon: CupertinoIcons.exclamationmark_triangle_fill,
                        ),
                      ],
                    ],
                  ),
                  if (o.customerName != null) ...[
                    const SizedBox(height: AppSpace.md),
                    Text(
                      context.tr(o.customerName!),
                      style: const TextStyle(
                        fontSize: AppFont.bodyLarge,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppSpace.lg),
                  ProgressLine(percent: o.percent),
                  const SizedBox(height: AppSpace.md),
                  _kv(context, l.plan, l.pcsShort(o.plan)),
                  _kv(
                    context,
                    l.ready,
                    '${l.pcsShort(o.ready)} (${o.percent.toStringAsFixed(0)}%)',
                  ),
                  _kv(context, l.sold, l.pcsShort(o.sold)),
                  if (o.deadline != null)
                    _kv(context, l.deadline, shortDate(o.deadline!)),
                  if (o.note != null) _kv(context, l.note, context.tr(o.note!)),
                ],
              ),
            ),
            if (chain != null)
              SectionCard(
                title: l.stagesTitle,
                child: Column(
                  children: [
                    for (final st in chain.orderStages(o.id))
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpace.sm,
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    context.tr(st.department.baseName),
                                  ),
                                ),
                                Text(
                                  '${l.pcsShort(st.done)} / ${l.pcsShort(o.plan)}',
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpace.sm),
                            ProgressLine(
                              percent: o.plan == 0
                                  ? 0
                                  : (st.done * 100 / o.plan).clamp(0, 100),
                            ),
                          ],
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpace.sm),
                      child: Row(
                        children: [
                          Expanded(child: Text(l.sold)),
                          Text('${l.pcsShort(o.sold)} / ${l.pcsShort(o.plan)}'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            if (o.lines.isNotEmpty)
              SectionCard(
                title: l.composition,
                child: Column(
                  children: [
                    for (final line in o.lines)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpace.sm,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    context.tr(
                                      [
                                            catalog?.type(line.typeId),
                                            catalog?.color(line.colorId),
                                            catalog?.size(line.sizeId),
                                          ]
                                          .where(
                                            (e) => e != null && e.isNotEmpty,
                                          )
                                          .join(' · '),
                                    ),
                                  ),
                                ),
                                Text(
                                  '${l.pcsShort(line.ready)} / ${l.pcsShort(line.plan)}',
                                  style: TextStyle(
                                    color: context.appPalette.text,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpace.sm),
                            ProgressLine(percent: line.percent),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            if (canManage &&
                (o.status == OrderStatus.yangi ||
                    o.status == OrderStatus.jarayonda))
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          _setStatus(context, ref, o.id, OrderStatus.bekor),
                      child: Text(l.statusCancelled),
                    ),
                  ),
                  const SizedBox(width: AppSpace.md),
                  Expanded(
                    child: AppButton(
                      label: l.statusDone,
                      icon: CupertinoIcons.checkmark,
                      onPressed: () =>
                          _setStatus(context, ref, o.id, OrderStatus.tugadi),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _setStatus(
    BuildContext context,
    WidgetRef ref,
    int id,
    OrderStatus status,
  ) async {
    final l = context.l10n;
    final question = status == OrderStatus.bekor
        ? l.orderCancelQuestion
        : l.orderDoneQuestion;
    if (!await confirmDialog(context, question)) return;
    try {
      await ref.read(orderRepositoryProvider).setStatus(id, status);
      if (context.mounted) context.toast(l.saved);
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  Widget _kv(BuildContext context, String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Expanded(
          child: Text(k, style: TextStyle(color: context.appPalette.muted)),
        ),
        const SizedBox(width: AppSpace.md),
        Flexible(
          child: Text(
            v,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
