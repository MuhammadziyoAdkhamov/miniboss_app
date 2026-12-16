/// "Bo'limlar va ma'lumotnomalar" (TZ 2-versiya, 14-ekran), faqat boshliq.
///
/// DEMO: ma'lumotlar telefonda saqlanadi (reference_data.dart).
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/widgets/dialogs.dart';
import '../../core/widgets/ios_kit.dart' show askText;
import '../../theme/app_colors.dart';
import '../../theme/stage_style.dart';
import 'reference_data.dart';

class ReferenceScreen extends ConsumerWidget {
  const ReferenceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final departments = ref.watch(departmentsProvider);
    final categories = ref.watch(expenseCategoriesProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text("Bo'limlar va ma'lumotnomalar"),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          const _DemoBadge(),
          const SizedBox(height: 16),
          const _SectionTitle("Bo'limlar"),
          switch (departments) {
            AsyncData(:final value) => _DepartmentsList(value),
            AsyncError(:final error) => Text('Xato: $error'),
            _ => const _Loading(),
          },
          const SizedBox(height: 8),
          Text(
            "Bosib turing — nomini o'zgartirish. Tutqichdan surib tartiblang. "
            'Bichuv va Upakovka joyidan qo\'zg\'almaydi.',
            style: TextStyle(
              fontSize: 15,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          const _SectionTitle('Xarajat kategoriyalari'),
          switch (categories) {
            AsyncData(:final value) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final kind in ExpenseKind.values)
                  _CategoryGroup(kind: kind, names: value.of(kind)),
              ],
            ),
            AsyncError(:final error) => Text('Xato: $error'),
            _ => const _Loading(),
          },
        ],
      ),
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(24),
    child: Center(child: CupertinoActivityIndicator()),
  );
}

/// To'q sariq "Demo" belgisi.
class _DemoBadge extends StatelessWidget {
  const _DemoBadge();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: AppColors.orange.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColors.orange),
    ),
    child: const Row(
      children: [
        Icon(CupertinoIcons.info_circle_fill, color: AppColors.orange),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Demo: Serverga ulanmagan, telefonda saqlanadi',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.orange,
            ),
          ),
        ),
      ],
    ),
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4),
    child: Text(
      text,
      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
    ),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    borderRadius: BorderRadius.circular(12),
    clipBehavior: Clip.antiAlias,
    child: child,
  );
}

class _DepartmentsList extends ConsumerWidget {
  const _DepartmentsList(this.items);
  final List<DepartmentSetting> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(departmentsProvider.notifier);
    return _Card(
      child: ReorderableListView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        buildDefaultDragHandles: false,
        itemCount: items.length,
        onReorderItem: (oldIndex, newIndex) {
          final delta = newIndex - oldIndex;
          if (delta == 0) return;
          notifier.move(items[oldIndex].stage, delta);
        },
        itemBuilder: (context, i) {
          final d = items[i];
          return _DepartmentRow(key: ValueKey(d.stage), setting: d, index: i);
        },
      ),
    );
  }
}

class _DepartmentRow extends ConsumerWidget {
  const _DepartmentRow({super.key, required this.setting, required this.index});
  final DepartmentSetting setting;
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = setting;
    final notifier = ref.read(departmentsProvider.notifier);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return InkWell(
      onLongPress: () async {
        final name = await askText(
          context,
          title: "Bo'lim nomi",
          initial: d.name,
        );
        if (name != null && name.trim().isNotEmpty) {
          await notifier.rename(d.stage, name);
        }
      },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: d.isActive ? d.stage.color : muted,
                child: Icon(d.stage.icon, color: Colors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      d.name,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: d.isActive ? null : muted,
                      ),
                    ),
                    if (d.isFixed)
                      Text(
                        "Doimiy bo'lim",
                        style: TextStyle(fontSize: 15, color: muted),
                      ),
                  ],
                ),
              ),
              SizedBox(
                height: 48,
                child: CupertinoSwitch(
                  value: d.isActive,
                  onChanged: d.isFixed
                      ? null
                      : (v) => notifier.setActive(d.stage, v),
                ),
              ),
              SizedBox(
                width: 48,
                height: 48,
                child: d.isFixed
                    ? null
                    : ReorderableDragStartListener(
                        index: index,
                        child: Icon(Icons.drag_handle_rounded, color: muted),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryGroup extends ConsumerWidget {
  const _CategoryGroup({required this.kind, required this.names});
  final ExpenseKind kind;
  final List<String> names;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(expenseCategoriesProvider.notifier);
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: Text(
              kind.label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: muted,
              ),
            ),
          ),
          _Card(
            child: Column(
              children: [
                for (final n in names) ...[
                  InkWell(
                    onLongPress: () => _actions(context, notifier, n),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 52),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Text(n, style: const TextStyle(fontSize: 17)),
                    ),
                  ),
                  const Divider(height: 1, indent: 16),
                ],
                InkWell(
                  onTap: () async {
                    final name = await askText(
                      context,
                      title: '${kind.label}: yangi kategoriya',
                    );
                    if (name != null) await notifier.add(kind, name);
                  },
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 52),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: const Row(
                      children: [
                        Icon(
                          CupertinoIcons.add_circled_solid,
                          color: AppColors.green,
                        ),
                        SizedBox(width: 10),
                        Text(
                          "Qo'shish",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: AppColors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _actions(
    BuildContext context,
    ExpenseCategoriesNotifier notifier,
    String name,
  ) => showActionsSheet(
    context,
    title: name,
    actions: [
      LongPressAction(
        label: "Nomini o'zgartirish",
        icon: CupertinoIcons.pencil,
        onTap: () async {
          final to = await askText(
            context,
            title: 'Kategoriya nomi',
            initial: name,
          );
          if (to != null) await notifier.rename(kind, name, to);
        },
      ),
      LongPressAction(
        label: "O'chirish",
        icon: CupertinoIcons.delete,
        destructive: true,
        onTap: () async {
          final ok = await confirmDelete(context, name);
          if (ok) await notifier.remove(kind, name);
        },
      ),
    ],
  );
}
