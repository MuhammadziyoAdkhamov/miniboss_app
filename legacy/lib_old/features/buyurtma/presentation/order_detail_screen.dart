import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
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

/// Zakaz sahifasi: avval holat va asosiy raqamlar, keyin rasm, bosqichlar va
/// tarkib, eng pastda amallar (bosh barmoq yetadigan joyda).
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
        builder: (o) {
          final p = context.appPalette;
          final overdue = o.isOverdue(tashkentToday());
          final open =
              o.status == OrderStatus.yangi ||
              o.status == OrderStatus.jarayonda;
          final hasNote = o.note != null && o.note!.trim().isNotEmpty;
          return PageList(
            children: [
              // 1. Holat va asosiy raqamlar.
              _SummaryCard(order: o, overdue: overdue),
              GroupSection(
                children: [
                  if (o.deadline != null)
                    GroupRow(
                      icon: overdue
                          ? CupertinoIcons.exclamationmark_triangle_fill
                          : CupertinoIcons.calendar,
                      iconColor: overdue ? AppColors.red : AppColors.orange,
                      title: l.deadline,
                      value: shortDate(o.deadline!),
                      valueColor: overdue ? p.danger : null,
                    ),
                  GroupRow(
                    icon: CupertinoIcons.cube_box_fill,
                    iconColor: AppColors.blue,
                    title: l.plan,
                    value: l.pcsShort(o.plan),
                  ),
                  GroupRow(
                    icon: CupertinoIcons.cart_fill,
                    iconColor: AppColors.green,
                    title: l.sold,
                    value: l.pcsShort(o.sold),
                  ),
                ],
              ),
              if (hasNote)
                SectionCard(
                  title: l.note,
                  child: Text(
                    context.tr(o.note!),
                    style: TextStyle(fontSize: AppFont.body, color: p.text),
                  ),
                ),
              // 2. Model rasmi (bo'lsa).
              ModelPhoto(modelId: o.modelId, height: 180),
              // 3. Bosqichlar va tarkib.
              if (chain != null)
                SectionCard(
                  title: l.stagesTitle,
                  child: Column(
                    children: [
                      for (final st in chain.orderStages(o.id))
                        _ProgressRow(
                          label: context.tr(st.department.baseName),
                          done: st.done,
                          plan: o.plan,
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
                        _ProgressRow(
                          label: context.tr(
                            [
                                  // Ilova zakazga tur tanlatmaydi (server talabi
                                  // uchun bitta tur qo'yiladi): nomi faqat
                                  // qatorlar turi har xil bo'lsa ma'noli.
                                  if (o.lines.any(
                                    (x) => x.typeId != line.typeId,
                                  ))
                                    catalog?.type(line.typeId),
                                  catalog?.color(line.colorId),
                                  catalog?.size(line.sizeId),
                                ]
                                .where((e) => e != null && e.isNotEmpty)
                                .join(' · '),
                          ),
                          done: line.ready,
                          plan: line.plan,
                        ),
                    ],
                  ),
                ),
              // 4. Amallar: faqat ochiq zakazda.
              if (canManage && open)
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: l.orderCancelAction,
                        icon: CupertinoIcons.xmark,
                        kind: AppButtonKind.secondary,
                        onPressed: () =>
                            _setStatus(context, ref, o.id, OrderStatus.bekor),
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
          );
        },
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
}

/// Bosh karta: holat, mijoz va tayyorlik (halqa + katta son).
class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.order, required this.overdue});
  final Order order;
  final bool overdue;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final o = order;
    final complete = o.plan <= o.ready;
    final color = complete
        ? p.success
        : overdue
        ? p.danger
        : p.accent;
    final customer = o.customerName?.trim() ?? '';
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              Pill(
                orderStatusLabel(l, o.status),
                color: orderStatusColor(context, o.status),
              ),
              if (overdue)
                Pill(
                  l.overdue,
                  color: p.danger,
                  icon: CupertinoIcons.exclamationmark_triangle_fill,
                ),
            ],
          ),
          if (customer.isNotEmpty) ...[
            const SizedBox(height: AppSpace.md),
            Text(
              context.tr(customer),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w600,
                color: p.text,
              ),
            ),
          ],
          const SizedBox(height: AppSpace.lg),
          Row(
            children: [
              ProgressRing(
                percent: o.percent,
                size: kMinTap + AppSpace.xl,
                color: color,
              ),
              const SizedBox(width: AppSpace.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l.ready,
                      style: TextStyle(fontSize: AppFont.label, color: p.muted),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        '${o.ready} / ${l.pcsShort(o.plan)}',
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: AppFont.headline,
                          fontWeight: FontWeight.w800,
                          color: p.text,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    Text(
                      complete
                          ? l.orderComplete
                          : l.orderLeft(l.pcsShort(o.plan - o.ready)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFont.label,
                        fontWeight: FontWeight.w600,
                        color: complete
                            ? p.success
                            : overdue
                            ? p.danger
                            : p.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bosqich yoki tarkib qatori: nom, "tayyor / reja" va progress chizig'i.
class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.label,
    required this.done,
    required this.plan,
  });
  final String label;
  final int done;
  final int plan;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final percent = plan == 0 ? 0.0 : (done * 100 / plan).clamp(0.0, 100.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: AppFont.body, color: p.text),
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Text(
                '$done / ${l.pcsShort(plan)}',
                style: TextStyle(
                  fontSize: AppFont.body,
                  fontWeight: FontWeight.w600,
                  color: p.text,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          ProgressLine(
            percent: percent,
            color: plan > 0 && done >= plan ? p.success : null,
          ),
        ],
      ),
    );
  }
}
