import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../data/permissions_repository.dart';
import '../data/staff_repository.dart';
import '../../../core/theme/tokens.dart';

/// Bos: boshqaruvchi va adminga qaysi bo'limlar ochiq ekanini tanlaydi.
class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return AppShell(
      title: l.staffPermissions,
      activePath: Routes.permissions,
      child: AsyncValueView(
        value: ref.watch(staffProvider),
        onRetry: () => ref.invalidate(staffProvider),
        builder: (all) {
          final heads = [
            for (final m in all)
              if (m.role == Role.boshqaruvchi && m.active) m,
          ];
          if (heads.isEmpty) {
            return const EmptyState(icon: CupertinoIcons.lock_shield);
          }
          return PageList(
            children: [
              GroupSection(
                children: [
                  for (final m in heads)
                    GroupRow(
                      icon: CupertinoIcons.lock_shield_fill,
                      iconColor: AppColors.indigo,
                      title: context.tr(m.fio),
                      subtitle: roleLabel(l, m.role),
                      onTap: () => showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        builder: (_) => _DepartmentsSheet(
                          userId: m.id,
                          name: context.tr(m.fio),
                        ),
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
}

class _DepartmentsSheet extends ConsumerStatefulWidget {
  const _DepartmentsSheet({required this.userId, required this.name});
  final int userId;
  final String name;

  @override
  ConsumerState<_DepartmentsSheet> createState() => _DepartmentsSheetState();
}

class _DepartmentsSheetState extends ConsumerState<_DepartmentsSheet> {
  Set<int>? _picked;
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await ref
          .read(permissionsRepositoryProvider)
          .setDepartments(widget.userId, _picked!.toList());
      ref.invalidate(staffDepartmentsProvider(widget.userId));
      ref.invalidate(departmentsProvider);
      if (!mounted) return;
      Navigator.pop(context);
      context.toast(context.l10n.saved);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final current = ref.watch(staffDepartmentsProvider(widget.userId));
    final depts = ref.watch(departmentsProvider).value ?? const [];
    final picked = _picked ?? current.value?.toSet();
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          0,
          AppSpace.xl,
          AppSpace.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFont.titleLarge,
                fontWeight: FontWeight.w700,
                color: context.appPalette.text,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            if (picked == null && current.hasError)
              ErrorState(
                error: current.error!,
                onRetry: () =>
                    ref.invalidate(staffDepartmentsProvider(widget.userId)),
              )
            else if (picked == null)
              const LoadingState()
            else ...[
              // Har bo'lim — alohida qator, o'ngda kalit (qator to'liq bosiladi).
              if (depts.isEmpty)
                const EmptyState()
              else
                GroupSection(
                  children: [
                    for (final d in depts)
                      _SwitchRow(
                        title: context.tr(d.fullName),
                        value: picked.contains(d.id),
                        onChanged: (v) => setState(() {
                          final s = {...picked};
                          v ? s.add(d.id) : s.remove(d.id);
                          _picked = s;
                        }),
                      ),
                  ],
                ),
              const SizedBox(height: AppSpace.xl),
              AppButton(
                label: l.save,
                icon: CupertinoIcons.checkmark,
                busy: _busy,
                onPressed: _save,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Kalitli qator: nom va o'ngda iOS kaliti. Butun qator bosiladi (≥48 px).
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: InkWell(
      onTap: () => onChanged(!value),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTap + AppSpace.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.sm,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: AppFont.bodyLarge,
                    color: context.appPalette.text,
                  ),
                ),
              ),
              const SizedBox(width: AppSpace.md),
              CupertinoSwitch(
                value: value,
                activeTrackColor: context.appPalette.success,
                onChanged: onChanged,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
