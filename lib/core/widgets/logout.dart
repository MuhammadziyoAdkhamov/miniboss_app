import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/local/database_provider.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../router/routes.dart';
import 'kit.dart';
import 'ui.dart';

/// Chiqishdan oldin yuborilmagan yozuvlarni tekshiradi: chiqishda navbat
/// o'chadi, shuning uchun bor bo'lsa ogohlantirib, tasdiq so'raydi.
/// Barcha "Chiqish" tugmalari (profil, keng menyu, "PIN-ni unutdim") shu orqali.
Future<void> confirmLogout(BuildContext context, WidgetRef ref) async {
  final auth = ref.read(authProvider);
  final demo = auth is AuthLoggedIn && auth.demo;
  if (!demo) {
    var unsent = 0;
    try {
      unsent = (await ref.read(databaseProvider).watchOutbox().first).length;
    } catch (_) {}
    if (!context.mounted) return;
    if (unsent > 0 &&
        !await confirmDialog(
          context,
          context.l10n.logoutUnsent(unsent),
          confirmLabel: context.l10n.logout,
        )) {
      return;
    }
  }
  await ref.read(authProvider.notifier).logout();
  if (context.mounted) GoRouter.maybeOf(context)?.go(Routes.login);
}
