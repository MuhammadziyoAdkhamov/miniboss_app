import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/router/routes.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../core/storage/settings.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  late final AuthUser _user;
  late final _first = TextEditingController(text: _user.firstName);
  late final _last = TextEditingController(text: _user.lastName);

  @override
  void initState() {
    super.initState();
    _user = (ref.read(authProvider) as AuthLoggedIn).user;
  }

  @override
  void dispose() {
    _first.dispose();
    _last.dispose();
    super.dispose();
  }

  String? _t(TextEditingController c) =>
      c.text.trim().isEmpty ? null : c.text.trim();

  /// Server rejimida avval `PUT /auth/men`; muvaffaqiyatli bo'lsa, telefondagi profil yangilanadi.
  Future<void> _save() async {
    final first = _t(_first);
    final last = _t(_last);
    final fio = [first, last].whereType<String>().join(' ');
    if (ref.read(apiModeProvider)) {
      try {
        await apiCall(
          () => ref
              .read(dioProvider)
              .put(
                '/auth/men',
                data: {
                  'ism': first,
                  'familiya': last,
                  if (fio.length >= 3) 'fio': fio,
                },
              ),
        );
      } catch (e) {
        if (mounted) context.toastError(e);
        return;
      }
      if (!mounted) return;
    }
    ref
        .read(authProvider.notifier)
        .updateUser(
          AuthUser(
            id: _user.id,
            fio: fio.isEmpty ? _user.fio : fio,
            role: _user.role,
            phone: _user.phone,
            departmentId: _user.departmentId,
            photoUrl: _user.photoUrl,
            photoSmallUrl: _user.photoSmallUrl,
            monthlySalary: _user.monthlySalary,
            firstName: first,
            lastName: last,
            birthDate: _user.birthDate,
            address: _user.address,
            extraPhone: _user.extraPhone,
            branch: _user.branch,
          ),
        );
    context.toast(context.l10n.saved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = ref.watch(authProvider);
    final sync = ref.watch(syncProvider);
    final user = state is AuthLoggedIn ? state.user : _user;
    final canManageOutbox = user.role == Role.bos || user.role == Role.admin;

    return Scaffold(
      appBar: AppBar(
        title: Text(l.profile),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.chevron_back),
          onPressed: () => context.canPop() ? context.pop() : context.go('/'),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: PageList(
            children: [
              Column(
                children: [
                  Avatar(name: context.tr(user.fio), radius: 40),
                  const SizedBox(height: 10),
                  Text(
                    context.tr(user.fio),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    roleLabel(l, user.role),
                    style: TextStyle(color: context.appPalette.accent),
                  ),
                ],
              ),
              SectionCard(
                child: Column(
                  children: [
                    TextField(
                      controller: _first,
                      decoration: InputDecoration(labelText: l.firstName),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _last,
                      decoration: InputDecoration(labelText: l.lastName),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      readOnly: true,
                      initialValue: user.phone,
                      decoration: InputDecoration(
                        labelText: l.phone,
                        helperText: l.phoneReadonly,
                        suffixIcon: const Icon(CupertinoIcons.lock, size: 18),
                      ),
                    ),
                    const SizedBox(height: 16),
                    GoldButton(
                      label: l.save,
                      icon: CupertinoIcons.checkmark,
                      onPressed: _save,
                    ),
                  ],
                ),
              ),
              SectionCard(
                title: l.language,
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: LanguageSwitch(),
                ),
              ),
              SectionCard(
                title: l.appearance,
                child: ChoiceGroup<AppThemeMode>(
                  choices: [
                    Choice(AppThemeMode.light, l.themeLight),
                    Choice(AppThemeMode.dark, l.themeDark),
                    Choice(AppThemeMode.blackGold, l.themeBlackGold),
                  ],
                  value: ref.watch(settingsProvider).theme,
                  onChanged: ref.read(settingsProvider.notifier).setTheme,
                ),
              ),
              if (user.role == Role.bos && ref.watch(apiModeProvider))
                SectionCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      CupertinoIcons.lock_shield,
                      color: context.appPalette.accent,
                    ),
                    title: Text(l.staffPermissions),
                    trailing: const Icon(CupertinoIcons.chevron_forward),
                    onTap: () => context.push(Routes.permissions),
                  ),
                ),
              if (user.role == Role.bos && ref.watch(apiModeProvider))
                SectionCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      CupertinoIcons.lock,
                      color: context.appPalette.accent,
                    ),
                    title: Text(l.passwords),
                    trailing: const Icon(CupertinoIcons.chevron_forward),
                    onTap: () => context.push(Routes.passwords),
                  ),
                ),
              if (canManageOutbox)
                SectionCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      CupertinoIcons.cloud_upload,
                      color: context.appPalette.accent,
                    ),
                    title: Text(l.unsent),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (sync.pendingCount > 0)
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: context.appPalette.danger,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${sync.pendingCount}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        const Icon(CupertinoIcons.chevron_forward),
                      ],
                    ),
                    onTap: () => context.push(Routes.outbox),
                  ),
                ),
              OutlinedButton.icon(
                onPressed: () async {
                  // Yuborilmagan yozuvlar chiqishda o'chadi — oldindan so'raymiz.
                  final unsent = sync.pendingCount + sync.rejectedCount;
                  if (unsent > 0 &&
                      !await confirmDialog(
                        context,
                        l.logoutUnsent(unsent),
                        confirmLabel: l.logout,
                      )) {
                    return;
                  }
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) context.go(Routes.login);
                },
                icon: const Icon(CupertinoIcons.square_arrow_right),
                label: Text(l.logout),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PasswordSheet extends ConsumerStatefulWidget {
  const PasswordSheet({super.key});

  @override
  ConsumerState<PasswordSheet> createState() => _PasswordSheetState();
}

class _PasswordSheetState extends ConsumerState<PasswordSheet> {
  final _old = TextEditingController();
  final _new = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _old.dispose();
    _new.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await ref
          .read(authRepositoryProvider)
          .changePassword(_old.text, _new.text);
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
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.changePassword,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _old,
                obscureText: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.oldPassword),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _new,
                obscureText: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l.newPassword,
                  helperText: l.passwordMin8,
                ),
              ),
              const SizedBox(height: 16),
              GoldButton(
                label: l.save,
                icon: CupertinoIcons.checkmark,
                busy: _busy,
                onPressed: _old.text.isNotEmpty && _new.text.length >= 8
                    ? _save
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
