import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_mode.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/router/routes.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../core/storage/settings.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/logout.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../../core/theme/tokens.dart';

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

  bool _saving = false;

  /// Server rejimida avval `PUT /profil`: javobdagi profil telefonga yoziladi.
  /// Bo'sh maydon yuborilmaydi (serverda `null` maydonni tozalaydi).
  Future<void> _save() async {
    if (_saving) return;
    final first = _t(_first);
    final last = _t(_last);
    // Ko'rinadigan ism faqat ikkala qism to'ldirilganda yangilanadi.
    final fio = first != null && last != null ? '$first $last' : null;
    final AuthUser updated;
    setState(() => _saving = true);
    try {
      if (ref.read(apiModeProvider)) {
        updated = await ref.read(authRepositoryProvider).updateProfile({
          'ism': ?first,
          'familiya': ?last,
          if (fio != null && fio.length >= 3 && fio.length <= 100) 'fio': fio,
        });
      } else {
        final s = ref.read(authProvider);
        final u = s is AuthLoggedIn ? s.user : _user;
        updated = AuthUser(
          id: u.id,
          fio: fio ?? u.fio,
          role: u.role,
          phone: u.phone,
          departmentId: u.departmentId,
          photoUrl: u.photoUrl,
          photoSmallUrl: u.photoSmallUrl,
          monthlySalary: u.monthlySalary,
          firstName: first ?? u.firstName,
          lastName: last ?? u.lastName,
          birthDate: u.birthDate,
          address: u.address,
          extraPhone: u.extraPhone,
          branch: u.branch,
        );
      }
    } catch (e) {
      if (mounted) context.toastError(e);
      return;
    } finally {
      if (mounted) setState(() => _saving = false);
    }
    if (!mounted) return;
    ref.read(authProvider.notifier).updateUser(updated);
    context.toast(context.l10n.saved);
  }

  void _changePassword() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const PasswordSheet(),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final state = ref.watch(authProvider);
    final sync = ref.watch(syncProvider);
    final user = state is AuthLoggedIn ? state.user : _user;
    // Router bilan bir xil: tikuvchidan boshqa hamma rol navbatni ko'radi.
    final canManageOutbox = user.role != Role.tikuvchi;
    final api = ref.watch(apiModeProvider);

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
                  const SizedBox(height: AppSpace.md),
                  Text(
                    context.tr(user.fio),
                    style: const TextStyle(
                      fontSize: AppFont.titleLarge,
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
                    const SizedBox(height: AppSpace.md),
                    TextField(
                      controller: _last,
                      decoration: InputDecoration(labelText: l.lastName),
                    ),
                    const SizedBox(height: AppSpace.md),
                    TextFormField(
                      readOnly: true,
                      initialValue: user.phone,
                      decoration: InputDecoration(
                        labelText: l.phone,
                        helperText: l.phoneReadonly,
                        suffixIcon: const Icon(CupertinoIcons.lock, size: 18),
                      ),
                    ),
                    const SizedBox(height: AppSpace.lg),
                    AppButton(
                      label: l.save,
                      icon: CupertinoIcons.checkmark,
                      busy: _saving,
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
              if (user.role == Role.bos && api)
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
              // Bos o'z parolini "Parollar" sahifasida o'zgartiradi; qolganlar shu yerda.
              if (user.role == Role.bos && api)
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
                )
              else if (api)
                SectionCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      CupertinoIcons.lock,
                      color: context.appPalette.accent,
                    ),
                    title: Text(l.changePassword),
                    trailing: const Icon(CupertinoIcons.chevron_forward),
                    onTap: _changePassword,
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
                            margin: const EdgeInsets.only(right: AppSpace.sm),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpace.sm,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: context.appPalette.danger,
                              borderRadius: BorderRadius.circular(AppRadius.md),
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
                onPressed: () => confirmLogout(context, ref),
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
    if (_busy) return;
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
                l.changePassword,
                style: const TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              TextField(
                controller: _old,
                obscureText: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.oldPassword),
              ),
              const SizedBox(height: AppSpace.md),
              TextField(
                controller: _new,
                obscureText: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l.newPassword,
                  helperText: l.passwordMin8,
                ),
              ),
              const SizedBox(height: AppSpace.lg),
              AppButton(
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
