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

    // Sozlama qatorlari: ruxsatlar, parol, yuborilmaganlar.
    final rows = <Widget>[
      if (user.role == Role.bos && api)
        GroupRow(
          icon: CupertinoIcons.lock_shield_fill,
          iconColor: AppColors.indigo,
          title: l.staffPermissions,
          onTap: () => context.push(Routes.permissions),
        ),
      // Bos o'z parolini "Parollar" sahifasida o'zgartiradi; qolganlar shu yerda.
      if (user.role == Role.bos && api)
        GroupRow(
          icon: CupertinoIcons.lock_fill,
          iconColor: AppColors.gray,
          title: l.passwords,
          onTap: () => context.push(Routes.passwords),
        )
      else if (api)
        GroupRow(
          icon: CupertinoIcons.lock_fill,
          iconColor: AppColors.gray,
          title: l.changePassword,
          onTap: _changePassword,
        ),
      if (canManageOutbox)
        GroupRow(
          icon: CupertinoIcons.cloud_upload_fill,
          iconColor: AppColors.blue,
          title: l.unsent,
          badge: sync.pendingCount,
          onTap: () => context.push(Routes.outbox),
        ),
    ];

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
          constraints: const BoxConstraints(maxWidth: _maxWidth),
          child: PageList(
            spacing: AppSpace.xl,
            children: [
              _ProfileHeader(user: user),
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _first,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(labelText: l.firstName),
                    ),
                    const SizedBox(height: AppSpace.md),
                    TextField(
                      controller: _last,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(labelText: l.lastName),
                    ),
                    const SizedBox(height: AppSpace.md),
                    TextFormField(
                      readOnly: true,
                      initialValue: user.phone,
                      decoration: InputDecoration(
                        labelText: l.phone,
                        helperText: l.phoneReadonly,
                        helperMaxLines: 2,
                        helperStyle: TextStyle(
                          fontSize: AppFont.label,
                          color: context.appPalette.muted,
                        ),
                        suffixIcon: const Icon(
                          CupertinoIcons.lock,
                          size: AppIcon.sm,
                        ),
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
              if (rows.isNotEmpty) GroupSection(children: rows),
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
              SectionCard(
                title: l.language,
                child: const Align(
                  alignment: Alignment.centerLeft,
                  child: LanguageSwitch(),
                ),
              ),
              AppButton(
                label: l.logout,
                icon: CupertinoIcons.square_arrow_right,
                kind: AppButtonKind.secondary,
                onPressed: () => confirmLogout(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Profil sahifasi planshetda shundan kengaymaydi.
const double _maxWidth = 640;

/// Tepada: rasm o'rnida bosh harflar, ism va rol.
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.user});
  final AuthUser user;

  @override
  Widget build(BuildContext context) {
    final name = context.tr(user.fio);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.sm),
      child: Column(
        children: [
          Avatar(name: name, radius: 40),
          const SizedBox(height: AppSpace.md),
          Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: AppFont.headline,
              fontWeight: FontWeight.w700,
              color: context.appPalette.text,
            ),
          ),
          const SizedBox(height: AppSpace.xxs),
          Text(
            roleLabel(context.l10n, user.role),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: AppFont.bodyLarge,
              fontWeight: FontWeight.w500,
              color: context.appPalette.accent,
            ),
          ),
        ],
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
    final ready = _old.text.isNotEmpty && _new.text.length >= 8;
    // Parollar faqat yuboriladi: hech qayerda saqlanmaydi va ko'rsatilmaydi.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                0,
                AppSpace.lg,
                AppSpace.md,
              ),
              child: Text(
                l.changePassword,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _old,
                      obscureText: true,
                      enableSuggestions: false,
                      autocorrect: false,
                      autofocus: true,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(labelText: l.oldPassword),
                    ),
                    const SizedBox(height: AppSpace.md),
                    TextField(
                      controller: _new,
                      obscureText: true,
                      enableSuggestions: false,
                      autocorrect: false,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => setState(() {}),
                      onSubmitted: (_) {
                        if (ready) _save();
                      },
                      decoration: InputDecoration(
                        labelText: l.newPassword,
                        helperText: l.passwordMin8,
                        helperMaxLines: 2,
                        helperStyle: TextStyle(
                          fontSize: AppFont.label,
                          color: context.appPalette.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // "Saqlash" doim pastda, klaviatura ustida.
            Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: AppButton(
                label: l.save,
                icon: CupertinoIcons.checkmark,
                busy: _busy,
                onPressed: ready ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
