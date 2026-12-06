import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../profil/presentation/profile_screen.dart';
import '../data/staff_repository.dart';
import '../domain/staff_models.dart';
import 'staff_screen.dart';

/// Bos: ilovaga kiradigan hamma xodimning parolini bir joyda almashtiradi.
/// O'zining paroli — eski parol bilan (server shuni talab qiladi).
class PasswordsScreen extends ConsumerWidget {
  const PasswordsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final auth = ref.watch(authProvider);
    final me = auth is AuthLoggedIn ? auth.user.id : null;
    return AppShell(
      title: l.passwords,
      activePath: Routes.passwords,
      child: AsyncValueView(
        value: ref.watch(staffProvider),
        onRetry: () => ref.invalidate(staffProvider),
        builder: (all) {
          final people = staffHeads(all);
          return PageList(
            onRefresh: () => ref.invalidate(staffProvider),
            children: [
              GroupSection(
                title: l.passwordsHint,
                children: [
                  for (final m in people)
                    GroupRow(
                      icon: CupertinoIcons.lock_fill,
                      iconColor: m.id == me ? AppColors.blue : AppColors.gray,
                      title: context.tr(m.fio),
                      subtitle: '${roleLabel(l, m.role)} · ${m.phone}',
                      onTap: () => m.id == me
                          ? _changeOwn(context)
                          : resetStaffPassword(
                              context,
                              ref,
                              m.id,
                              title: l.newPasswordFor(context.tr(m.fio)),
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

  void _changeOwn(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const PasswordSheet(),
  );
}
