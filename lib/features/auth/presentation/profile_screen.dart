import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_error.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/auth/role.dart';
import '../../../core/auth/session.dart';
import '../../../core/format/phone.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/settings/app_settings.dart';
import '../../../core/widgets/ios_kit.dart'
    show Avatar, Choice, ChoiceGroup, GroupRow, GroupSection, PageList;
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/save_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../routing/menu.dart';
import '../../../theme/app_colors.dart';
import '../../reference/presentation/reference_screen.dart';
import '../../reference/reference_strings.dart';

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
      body: PageList(
        children: [
          GroupSection(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Avatar(name: user.fullName, radius: 30),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            roleLabel(l, user.role),
                            style: TextStyle(
                              fontSize: 16,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (user.filialName != null || user.phone != null)
            GroupSection(
              children: [
                if (user.filialName != null)
                  GroupRow(
                    icon: CupertinoIcons.building_2_fill,
                    iconColor: AppColors.blue,
                    title: user.filialName!,
                  ),
                if (user.phone != null)
                  GroupRow(
                    icon: CupertinoIcons.phone_fill,
                    iconColor: AppColors.green,
                    title: formatPhone(user.phone),
                  ),
              ],
            ),
          if (user.role == Role.boss || user.role == Role.headManager)
            GroupSection(
              children: [
                GroupRow(
                  icon: CupertinoIcons.slider_horizontal_3,
                  iconColor: AppColors.indigo,
                  title: ReferenceStrings.title,
                  onTap: () => Navigator.of(context).push(
                    CupertinoPageRoute<void>(
                      builder: (_) => const ReferenceScreen(),
                    ),
                  ),
                ),
              ],
            ),
          const AppearanceSection(),
          GroupSection(
            children: [
              GroupRow(
                icon: CupertinoIcons.lock_fill,
                iconColor: AppColors.orange,
                title: l.profileChangePassword,
                onTap: () => Navigator.of(context).push(
                  CupertinoPageRoute<void>(
                    builder: (_) => const ChangePasswordScreen(),
                  ),
                ),
              ),
            ],
          ),
          GroupSection(
            children: [
              GroupRow(
                icon: CupertinoIcons.square_arrow_right,
                iconColor: theme.colorScheme.error,
                title: l.profileLogout,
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
        ],
      ),
    );
  }
}

/// Ko'rinish (Oq, Qora, Qora va tillarang) va yozuv o'lchami. Tanlov
/// qurilmada saqlanadi va darhol qo'llanadi.
class AppearanceSection extends ConsumerWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    return GroupSection(
      title: "Ko'rinish",
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChoiceGroup<AppThemeMode>(
                choices: [
                  for (final m in AppThemeMode.values) Choice(m, themeLabel(m)),
                ],
                value: settings.theme,
                onChanged: notifier.setTheme,
              ),
              const SizedBox(height: 20),
              Text(
                "Yozuv o'lchami",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 10),
              ChoiceGroup<TextSize>(
                choices: [for (final t in TextSize.values) Choice(t, t.label)],
                value: settings.textSize,
                onChanged: notifier.setTextSize,
              ),
            ],
          ),
        ),
      ],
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
