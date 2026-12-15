import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/auth/session.dart';
import '../../../core/format/phone.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/save_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../routing/menu.dart';

/// Profil: ism, rol, filial; parolni o'zgartirish; chiqish (TZ 6.15).
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return SectionScaffold(
      section: AppSection.profile,
      title: l.sectionProfile,
      showFilialPicker: false,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.fullName, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(roleLabel(l, user.role), style: theme.textTheme.bodyLarge),
                  if (user.filialName != null) ...[
                    const SizedBox(height: 4),
                    Text(user.filialName!, style: theme.textTheme.bodyLarge),
                  ],
                  if (user.phone != null) ...[
                    const SizedBox(height: 4),
                    Text(formatPhone(user.phone), style: theme.textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  minTileHeight: 56,
                  leading: const Icon(Icons.lock_outline),
                  title: Text(l.profileChangePassword),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ChangePasswordScreen(),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  minTileHeight: 56,
                  leading: Icon(Icons.logout, color: theme.colorScheme.error),
                  title: Text(
                    l.profileLogout,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                  onTap: () async {
                    final ok = await confirmAction(
                      context,
                      title: l.profileLogoutConfirm,
                      confirmLabel: l.profileLogout,
                      destructive: true,
                    );
                    if (ok) await ref.read(sessionProvider.notifier).logout();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _old = TextEditingController();
  final _new = TextEditingController();
  bool _saving = false;
  Map<String, String> _errors = const {};

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _errors = const {};
    });
    final l = AppL10n.of(context);
    try {
      await ref
          .read(sessionProvider.notifier)
          .changePassword(oldPassword: _old.text, newPassword: _new.text);
      if (!mounted) return;
      showSnack(context, l.profilePasswordChanged);
      Navigator.of(context).pop();
    } on ApiFailure catch (e) {
      if (!mounted) return;
      if (e.fieldErrors.isNotEmpty) {
        setState(() => _errors = e.fieldErrors);
      } else if (e.kind == FailureKind.unauthorized ||
          e.kind == FailureKind.validation ||
          e.kind == FailureKind.conflict) {
        setState(() => _errors = {'old_password': e.message ?? l.loginWrong});
      } else {
        showFailure(context, e);
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.profileChangePassword)),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(
              controller: _old,
              label: l.profileOldPassword,
              required: true,
              obscure: true,
              serverError: _errors['old_password'],
            ),
            AppTextField(
              controller: _new,
              label: l.profileNewPassword,
              required: true,
              obscure: true,
              helper: l.passwordMin,
              serverError: _errors['new_password'],
              validator: (v) => (v ?? '').length < 4 ? l.passwordMin : null,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SaveButton(onPressed: _save, saving: _saving),
    );
  }
}

/// Keng ekran tekshiruvi (formalar markazda, tor kenglikda).
Widget constrainedForm(BuildContext context, Widget child) => isWide(context)
    ? Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: child,
        ),
      )
    : child;
