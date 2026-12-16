/// "Xarajat kategoriyalari" ekrani. Serverda saqlanadi, faqat Boshliq
/// o'zgartiradi.
library;

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/role.dart';
import '../../../core/auth/session.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/ios_kit.dart'
    show GroupRow, GroupSection, PageList, askText;
import '../../../core/widgets/paged_list.dart' show runAction;
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart';
import '../../../theme/tokens.dart';
import '../reference_data.dart';
import '../reference_strings.dart';

/// Xarajat kategoriyalari ro'yxati.
class ReferenceScreen extends ConsumerWidget {
  const ReferenceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(currentUserProvider.select((u) => u?.role));
    return Scaffold(
      appBar: AppBar(title: const Text(ReferenceStrings.title)),
      body: _CategoriesTab(canEdit: role == Role.boss),
    );
  }
}

/// Ro'yxat ostidagi kulrang izoh.
class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
    child: Text(
      text,
      style: TextStyle(
        fontSize: AppFont.body,
        height: 1.3,
        color: context.appPalette.muted,
      ),
    ),
  );
}

class _CategoriesTab extends ConsumerWidget {
  const _CategoriesTab({required this.canEdit});

  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(expenseCategoriesProvider);
    return AsyncBody<ExpenseCategories>(
      value: value,
      onRetry: () => ref.invalidate(expenseCategoriesProvider),
      data: (cats) => PageList(
        children: [
          for (final kind in ExpenseKind.values)
            _CategoryGroup(kind: kind, names: cats.of(kind), canEdit: canEdit),
          _Note(
            canEdit
                ? ReferenceStrings.categoriesHint
                : ReferenceStrings.categoriesReadOnly,
          ),
        ],
      ),
    );
  }
}

class _CategoryGroup extends ConsumerWidget {
  const _CategoryGroup({
    required this.kind,
    required this.names,
    required this.canEdit,
  });

  final ExpenseKind kind;
  final List<String> names;
  final bool canEdit;

  (IconData, Color) get _style => switch (kind) {
    ExpenseKind.market => (CupertinoIcons.cart_fill, AppColors.orange),
    ExpenseKind.other => (CupertinoIcons.creditcard_fill, AppColors.purple),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (icon, color) = _style;
    return GroupSection(
      title: kind.label,
      children: [
        for (final name in names)
          GroupRow(
            key: ValueKey('${kind.name}/$name'),
            icon: icon,
            iconColor: color,
            title: name,
            onTap: canEdit ? () => _showActions(context, ref, name) : null,
            onLongPress: canEdit
                ? () => _showActions(context, ref, name)
                : null,
          ),
        if (names.isEmpty && !canEdit)
          GroupRow(
            icon: icon,
            iconColor: kSkippedStageColor,
            title: ReferenceStrings.noCategories,
          ),
        if (canEdit)
          GroupRow(
            icon: CupertinoIcons.add,
            iconColor: AppColors.green,
            title: ReferenceStrings.addCategory,
            onTap: () => unawaited(
              _add(context, ref.read(expenseCategoriesProvider.notifier)),
            ),
          ),
      ],
    );
  }

  void _showActions(BuildContext context, WidgetRef ref, String name) {
    final notifier = ref.read(expenseCategoriesProvider.notifier);
    unawaited(
      showActionsSheet(
        context,
        title: name,
        actions: [
          LongPressAction(
            label: ReferenceStrings.edit,
            icon: CupertinoIcons.pencil,
            onTap: () => unawaited(_edit(context, notifier, name)),
          ),
          LongPressAction(
            label: ReferenceStrings.delete,
            icon: CupertinoIcons.delete,
            destructive: true,
            onTap: () => unawaited(_delete(context, notifier, name)),
          ),
        ],
      ),
    );
  }

  Future<void> _add(
    BuildContext context,
    ExpenseCategoriesNotifier notifier,
  ) async {
    final r = await askText(
      context,
      title: ReferenceStrings.newCategory(kind.label),
      label: ReferenceStrings.categoryName,
    );
    final name = r?.trim() ?? '';
    if (name.isEmpty) return;
    if (names.contains(name)) {
      if (context.mounted) showSnack(context, ReferenceStrings.categoryExists);
      return;
    }
    if (!context.mounted) return;
    await runAction(context, () => notifier.add(kind, name));
  }

  Future<void> _edit(
    BuildContext context,
    ExpenseCategoriesNotifier notifier,
    String from,
  ) async {
    if (!context.mounted) return;
    final r = await askText(
      context,
      title: ReferenceStrings.editCategory,
      initial: from,
      label: ReferenceStrings.categoryName,
    );
    final name = r?.trim() ?? '';
    if (name.isEmpty || name == from) return;
    if (names.contains(name)) {
      if (context.mounted) showSnack(context, ReferenceStrings.categoryExists);
      return;
    }
    if (!context.mounted) return;
    await runAction(context, () => notifier.rename(kind, from, name));
  }

  Future<void> _delete(
    BuildContext context,
    ExpenseCategoriesNotifier notifier,
    String name,
  ) async {
    if (!context.mounted) return;
    final ok = await confirmAction(
      context,
      title: ReferenceStrings.deleteCategoryTitle,
      body: ReferenceStrings.deleteCategoryBody(name),
      confirmLabel: ReferenceStrings.delete,
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    await runAction(context, () => notifier.remove(kind, name));
  }
}
