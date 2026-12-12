import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../data/sale_repository.dart';
import '../domain/sale_models.dart';

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final name = (await askText(
      context,
      title: l.newCustomer,
      label: l.customerName,
    ))?.trim();
    if (name == null || name.length < 2) return;
    try {
      await ref.read(saleRepositoryProvider).addCustomer(name);
      if (!context.mounted) return;
      ref.invalidate(customersProvider);
      context.toast(l.saved);
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  Future<void> _manage(BuildContext context, WidgetRef ref, Customer c) async {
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
              title: Text(l.edit),
              onTap: () => Navigator.pop(ctx, 'edit'),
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
        final name = (await askText(
          context,
          title: l.edit,
          label: l.customerName,
          initial: c.name,
        ))?.trim();
        if (name == null || name.length < 2) return;
        await repo.renameCustomer(c.id, name);
        if (context.mounted) context.toast(l.saved);
      } else {
        if (!await confirmDialog(
              context,
              l.deleteQuestionNamed(context.tr(c.name)),
              confirmLabel: l.delete,
            ) ||
            !context.mounted) {
          return;
        }
        await repo.deleteCustomer(c.id);
        if (context.mounted) context.toast(l.deleted);
      }
      if (context.mounted) ref.invalidate(customersProvider);
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final customers = ref.watch(customersProvider(''));
    return AppShell(
      title: l.customers,
      activePath: Routes.customers,
      // Asosiy amal pastda — bosh barmoq yetadigan joyda.
      fab: FloatingActionButton.extended(
        onPressed: () => _add(context, ref),
        icon: const Icon(CupertinoIcons.person_add),
        label: Text(l.newCustomer),
      ),
      child: AsyncValueView(
        value: customers,
        onRetry: () => ref.invalidate(customersProvider),
        builder: (list) => PageList(
          onRefresh: () => ref.invalidate(customersProvider),
          withFab: true,
          children: [
            if (list.isEmpty)
              const EmptyState(icon: CupertinoIcons.person_3)
            else ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                child: Text(
                  l.holdToEdit,
                  style: TextStyle(
                    fontSize: AppFont.caption,
                    color: context.appPalette.muted,
                  ),
                ),
              ),
              GroupSection(
                children: [
                  for (final Customer c in list)
                    GroupRow(
                      icon: CupertinoIcons.person_fill,
                      iconColor: AppColors.indigo,
                      title: context.tr(c.name),
                      subtitle: c.phone,
                      onLongPress: () => _manage(context, ref, c),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
