import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/sale_repository.dart';
import '../domain/sale_models.dart';

class SalesScreen extends ConsumerWidget {
  const SalesScreen({super.key});

  Future<void> _manage(
    BuildContext context,
    WidgetRef ref,
    SaleRecord s,
  ) async {
    final l = context.l10n;
    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                CupertinoIcons.pencil,
                color: context.appPalette.accent,
              ),
              title: Text(l.editQuantity),
              onTap: () => Navigator.pop(ctx, 'edit'),
            ),
            ListTile(
              leading: Icon(
                CupertinoIcons.person,
                color: context.appPalette.accent,
              ),
              title: Text(l.changeCustomer),
              onTap: () => Navigator.pop(ctx, 'customer'),
            ),
            ListTile(
              leading: Icon(
                CupertinoIcons.delete,
                color: context.appPalette.danger,
              ),
              title: Text(l.delete),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) return;
    final repo = ref.read(saleRepositoryProvider);
    try {
      if (action == 'edit') {
        final q = await askNumber(
          context,
          title: l.editQuantity,
          initial: s.quantity,
        );
        if (q != null && q > 0) await repo.updateSale(s.id, quantity: q);
      } else if (action == 'customer') {
        final list = await ref.read(customersProvider('').future);
        if (!context.mounted) return;
        final id = await showModalBottomSheet<int>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          builder: (ctx) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: GroupSection(
                children: [
                  for (final c in list)
                    GroupRow(
                      icon: CupertinoIcons.person_fill,
                      iconColor: AppColors.indigo,
                      title: context.tr(c.name),
                      onTap: () => Navigator.pop(ctx, c.id),
                    ),
                ],
              ),
            ),
          ),
        );
        if (id != null) await repo.updateSale(s.id, customerId: id);
      } else if (await confirmDialog(
        context,
        l.deleteQuestion,
        confirmLabel: l.delete,
      )) {
        await repo.deleteSale(s.id);
      }
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(authProvider);
    final isBos = state is AuthLoggedIn && state.user.role == Role.bos;
    final canManage =
        state is AuthLoggedIn &&
        (state.user.role == Role.bos || state.user.role == Role.sotuvchi);
    final sales = ref.watch(salesProvider);
    final catalog = ref.watch(catalogProvider).value;
    final names = {
      for (final c
          in ref.watch(customersProvider('')).value ?? const <Customer>[])
        c.id: c.name,
    };

    return AppShell(
      title: switch (ref.watch(authProvider)) {
        AuthLoggedIn(:final user) when user.role == Role.sotuvchi => l.mySales,
        _ => l.salesAll,
      },
      activePath: Routes.sales,
      child: AsyncValueView(
        value: sales,
        onRetry: () => ref.invalidate(salesProvider),
        builder: (list) {
          final byDay = <DateTime, List<SaleRecord>>{};
          for (final s in list) {
            byDay.putIfAbsent(s.date, () => []).add(s);
          }
          final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
          return PageList(
            onRefresh: () => ref.invalidate(salesProvider),
            children: [
              if (days.isEmpty) const EmptyState(),
              if (days.isNotEmpty && canManage)
                Text(
                  l.holdToEdit,
                  style: TextStyle(
                    fontSize: 15,
                    color: context.appPalette.muted,
                  ),
                ),
              for (final d in days)
                SectionCard(
                  title: dayHeading(context, d),
                  trailing: Text(
                    l.pcs(byDay[d]!.fold<int>(0, (a, s) => a + s.quantity)),
                    style: TextStyle(
                      color: context.appPalette.text,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: Column(
                    children: [
                      for (final s in byDay[d]!)
                        InkWell(
                          onLongPress: canManage
                              ? () => _manage(context, ref, s)
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        catalog == null
                                            ? ''
                                            : productLabel(
                                                context,
                                                catalog,
                                                modelId: s.modelId,
                                                typeId: s.typeId,
                                                colorId: s.colorId,
                                                sizeId: s.sizeId,
                                              ),
                                      ),
                                      if (s.customerId != null &&
                                          names[s.customerId] != null)
                                        Text(
                                          context.tr(names[s.customerId]!),
                                          style: TextStyle(
                                            color: context.appPalette.muted,
                                            fontSize: 16,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      l.pcsShort(s.quantity),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (isBos && s.total != null)
                                      Text(
                                        somText(context, s.total),
                                        style: TextStyle(
                                          color: context.appPalette.accent,
                                          fontSize: 16,
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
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
