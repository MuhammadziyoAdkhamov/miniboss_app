/// "Bo'limlar va ma'lumotnomalar" (TZ 2-versiya, 14-ekran).
///
/// DEMO: o'zgarishlar shu qurilmada saqlanadi (backend qo'shgach API ga
/// ulanadi). Bo'limlarni Boshliq va Bosh menejer, xarajat kategoriyalarini
/// faqat Boshliq o'zgartiradi.
library;

import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/role.dart';
import '../../../core/auth/session.dart';
import '../../../core/domain/stage.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/ios_kit.dart'
    show AppButton, AppButtonKind, GroupRow, GroupSection, PageList, askText;
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart';
import '../../../theme/tokens.dart';
import '../reference_data.dart';
import '../reference_strings.dart';

enum _Tab { departments, categories }

/// Bo'limlar (tartib, nom, faollik) va xarajat kategoriyalari.
class ReferenceScreen extends ConsumerStatefulWidget {
  const ReferenceScreen({super.key});

  @override
  ConsumerState<ReferenceScreen> createState() => _ReferenceScreenState();
}

class _ReferenceScreenState extends ConsumerState<ReferenceScreen> {
  _Tab _tab = _Tab.departments;

  @override
  Widget build(BuildContext context) {
    final role = ref.watch(currentUserProvider.select((u) => u?.role));
    return Scaffold(
      appBar: AppBar(title: const Text(ReferenceStrings.title)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.lg,
              AppSpace.sm,
              AppSpace.lg,
              AppSpace.md,
            ),
            child: SizedBox(
              width: double.infinity,
              child: CupertinoSlidingSegmentedControl<_Tab>(
                groupValue: _tab,
                children: const {
                  _Tab.departments: _SegmentLabel(
                    ReferenceStrings.tabDepartments,
                  ),
                  _Tab.categories: _SegmentLabel(
                    ReferenceStrings.tabCategories,
                  ),
                },
                onValueChanged: (v) =>
                    setState(() => _tab = v ?? _Tab.departments),
              ),
            ),
          ),
          Expanded(
            child: switch (_tab) {
              _Tab.departments => _DepartmentsTab(
                canEdit: role == Role.boss || role == Role.headManager,
              ),
              _Tab.categories => _CategoriesTab(canEdit: role == Role.boss),
            },
          ),
        ],
      ),
    );
  }
}

class _SegmentLabel extends StatelessWidget {
  const _SegmentLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      vertical: AppSpace.md,
      horizontal: AppSpace.xs,
    ),
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontSize: AppFont.body,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

/// Yuqoridagi ogohlantirish: hozircha demo, qurilmada saqlanadi.
class _DemoBanner extends StatelessWidget {
  const _DemoBanner();

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: p.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: p.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(CupertinoIcons.info_circle_fill, color: p.accent, size: 26),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Text(
              ReferenceStrings.demoBanner,
              style: TextStyle(
                fontSize: AppFont.body,
                height: 1.3,
                color: p.text,
              ),
            ),
          ),
        ],
      ),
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

// ---------------------------------------------------------------------------
// Bo'limlar.
// ---------------------------------------------------------------------------

class _DepartmentsTab extends ConsumerWidget {
  const _DepartmentsTab({required this.canEdit});

  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(departmentsProvider);
    return AsyncBody<List<DepartmentSetting>>(
      value: value,
      onRetry: () => ref.invalidate(departmentsProvider),
      data: (list) => PageList(
        children: [
          const _DemoBanner(),
          GroupSection(
            title: ReferenceStrings.departmentsTitle,
            children: [
              for (var i = 0; i < list.length; i++)
                _DepartmentRow(
                  key: ValueKey(list[i].stage),
                  setting: list[i],
                  position: i + 1,
                  canEdit: canEdit,
                  // Bichuv (0) va Upakovka (oxirgi) joyidan qo'zg'almaydi.
                  canMoveUp: i > 1 && i < list.length - 1,
                  canMoveDown: i > 0 && i < list.length - 2,
                ),
            ],
          ),
          if (canEdit) ...[
            AppButton(
              label: ReferenceStrings.addDepartment,
              kind: AppButtonKind.secondary,
              onPressed: () => unawaited(_showAddInfo(context)),
            ),
            const _Note(ReferenceStrings.departmentsHint),
          ],
          const _Note(ReferenceStrings.positionNote),
        ],
      ),
    );
  }

  Future<void> _showAddInfo(BuildContext context) => showCupertinoDialog<void>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => CupertinoAlertDialog(
      title: const Text(
        ReferenceStrings.addDepartmentTitle,
        style: TextStyle(fontSize: AppFont.bodyLarge),
      ),
      content: const Padding(
        padding: EdgeInsets.only(top: AppSpace.sm),
        child: Text(
          ReferenceStrings.addDepartmentInfo,
          style: TextStyle(fontSize: AppFont.body),
        ),
      ),
      actions: [
        CupertinoDialogAction(
          isDefaultAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: const Text(ReferenceStrings.understood),
        ),
      ],
    ),
  );
}

class _DepartmentRow extends ConsumerWidget {
  const _DepartmentRow({
    super.key,
    required this.setting,
    required this.position,
    required this.canEdit,
    required this.canMoveUp,
    required this.canMoveDown,
  });

  final DepartmentSetting setting;

  /// Ro'yxatdagi tartib raqami (1 dan).
  final int position;
  final bool canEdit;
  final bool canMoveUp;
  final bool canMoveDown;

  String get _status {
    final d = setting;
    final status = switch (d.stage) {
      Stage.bichuv => ReferenceStrings.alwaysFirst,
      Stage.upakovka => ReferenceStrings.alwaysLast,
      _ when !d.isActive => ReferenceStrings.inactive,
      _ => ReferenceStrings.active,
    };
    return d.name == d.stage.title
        ? status
        : '$status · ${ReferenceStrings.originalName(d.stage.title)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = setting;
    final actions = canEdit ? () => _showActions(context, ref) : null;
    final row = GroupRow(
      icon: d.stage.icon,
      iconColor: d.isActive ? d.stage.color : kSkippedStageColor,
      title: '$position. ${d.name}',
      subtitle: _status,
      onTap: actions,
      onLongPress: actions,
    );
    return Row(
      children: [
        Expanded(child: d.isActive ? row : Opacity(opacity: 0.5, child: row)),
        if (d.isFixed)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpace.lg),
            child: Icon(
              CupertinoIcons.lock_fill,
              size: 24,
              color: context.appPalette.muted,
              semanticLabel: ReferenceStrings.locked,
            ),
          )
        else if (canEdit) ...[
          _MoveButton(
            icon: CupertinoIcons.arrow_up,
            tooltip: ReferenceStrings.moveUp,
            onPressed: canMoveUp ? () => _move(ref, -1) : null,
          ),
          _MoveButton(
            icon: CupertinoIcons.arrow_down,
            tooltip: ReferenceStrings.moveDown,
            onPressed: canMoveDown ? () => _move(ref, 1) : null,
          ),
          const SizedBox(width: AppSpace.xs),
        ],
      ],
    );
  }

  void _move(WidgetRef ref, int delta) => unawaited(
    ref.read(departmentsProvider.notifier).move(setting.stage, delta),
  );

  void _showActions(BuildContext context, WidgetRef ref) {
    final d = setting;
    final notifier = ref.read(departmentsProvider.notifier);
    unawaited(
      showActionsSheet(
        context,
        title: d.name,
        actions: [
          LongPressAction(
            label: ReferenceStrings.rename,
            icon: CupertinoIcons.pencil,
            onTap: () => unawaited(_rename(context, notifier)),
          ),
          if (!d.isFixed)
            d.isActive
                ? LongPressAction(
                    label: ReferenceStrings.deactivate,
                    icon: CupertinoIcons.pause_circle,
                    destructive: true,
                    onTap: () => unawaited(notifier.setActive(d.stage, false)),
                  )
                : LongPressAction(
                    label: ReferenceStrings.activate,
                    icon: CupertinoIcons.play_circle,
                    onTap: () => unawaited(notifier.setActive(d.stage, true)),
                  ),
        ],
      ),
    );
  }

  Future<void> _rename(
    BuildContext context,
    DepartmentsNotifier notifier,
  ) async {
    if (!context.mounted) return;
    final r = await askText(
      context,
      title: ReferenceStrings.rename,
      initial: setting.name,
      label: ReferenceStrings.departmentName,
    );
    final name = r?.trim() ?? '';
    if (name.isEmpty || name == setting.name) return;
    await notifier.rename(setting.stage, name);
  }
}

/// Bo'limni yuqoriga/pastga surish tugmasi (≥48 bosish maydoni).
class _MoveButton extends StatelessWidget {
  const _MoveButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return IconButton(
      icon: Icon(icon, size: 26),
      tooltip: tooltip,
      color: p.accent,
      disabledColor: p.chevron,
      constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      onPressed: onPressed,
    );
  }
}

// ---------------------------------------------------------------------------
// Xarajat kategoriyalari.
// ---------------------------------------------------------------------------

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
          const _DemoBanner(),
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
    await notifier.add(kind, name);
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
    await notifier.rename(kind, from, name);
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
    if (ok) await notifier.remove(kind, name);
  }
}
