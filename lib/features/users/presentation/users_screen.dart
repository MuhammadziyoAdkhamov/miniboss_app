import '../../../theme/stage_style.dart';
import '../../../core/widgets/ios_kit.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/auth/role.dart';
import '../../../core/auth/user.dart';
import '../../../core/format/phone.dart';
import '../../../core/format/phone_input.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/paged_list.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../core/widgets/search_row.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../routing/menu.dart';

/// Foydalanuvchilar (faqat Boshliq, TZ 6.11).
class UsersScreen extends ConsumerStatefulWidget {
  const UsersScreen({super.key});

  @override
  ConsumerState<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends ConsumerState<UsersScreen> {
  String _q = '';
  bool? _active = true;

  PagedQuery get _query =>
      PagedQuery('/users', {'q': _q, 'is_active': _active}, User.fromJson);

  Future<void> _openForm([User? user]) async {
    final saved = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => UserFormScreen(user: user)));
    if (saved == true) invalidateLists(ref);
  }

  Future<void> _toggleBlock(User u) async {
    final l = AppL10n.of(context);
    if (u.isActive) {
      final ok = await confirmAction(
        context,
        title: l.usersBlock,
        body: l.usersBlockConfirm(u.fullName),
        confirmLabel: l.usersBlock,
        destructive: true,
      );
      if (!ok || !mounted) return;
    }
    final done = await runAction(
      context,
      () => ref.read(usersRepositoryProvider).update(u.id, {
        'is_active': !u.isActive,
      }),
      success: l.commonSaved,
    );
    if (done) invalidateLists(ref);
  }

  Future<void> _resetPassword(User u) async {
    final l = AppL10n.of(context);
    final password = await askPassword(context, title: l.usersResetPassword);
    if (password == null || !mounted) return;
    await runAction(
      context,
      () => ref.read(usersRepositoryProvider).resetPassword(u.id, password),
      success: l.usersResetPasswordDone,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return SectionScaffold(
      section: AppSection.users,
      title: l.sectionUsers,
      showFilialPicker: false,
      fab: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: Text(l.commonAdd),
      ),
      body: Column(
        children: [
          SearchBarRow(
            onChanged: (v) => setState(() => _q = v),
            chips: [
              FilterOption(
                l.usersFilterActive,
                _active == true,
                () => setState(() => _active = true),
              ),
              FilterOption(
                l.usersFilterBlocked,
                _active == false,
                () => setState(() => _active = false),
              ),
              FilterOption(
                l.commonAll,
                _active == null,
                () => setState(() => _active = null),
              ),
            ],
          ),
          Expanded(
            child: QueryList<User>(
              query: _query,
              empty: EmptyState(
                text: l.usersEmpty,
                actionLabel: l.commonAdd,
                onAction: () => _openForm(),
              ),
              itemBuilder: (context, u) => GroupRow(
                icon: CupertinoIcons.person_fill,
                iconColor: u.isActive
                    ? sectionColor(AppSection.users)
                    : kSkippedStageColor,
                title: u.fullName,
                subtitle: [
                  [
                    roleLabel(l, u.role),
                    if (u.filialName != null) u.filialName!,
                  ].join(' · '),
                  // Telefon alohida qatorda: uzun bo'lsa o'rtasidan bo'linmaydi.
                  formatPhone(u.phone),
                ].where((e) => e.isNotEmpty).join('\n'),
                value: u.isActive ? null : l.usersBlocked,
                valueColor: u.isActive
                    ? null
                    : Theme.of(context).colorScheme.error,
                onTap: () => _openForm(u),
                onLongPress: () => showActionsSheet(
                  context,
                  title: u.fullName,
                  actions: [
                    LongPressAction(
                      label: l.commonEdit,
                      icon: Icons.edit_outlined,
                      onTap: () => _openForm(u),
                    ),
                    LongPressAction(
                      label: l.usersResetPassword,
                      icon: Icons.key_outlined,
                      onTap: () => _resetPassword(u),
                    ),
                    LongPressAction(
                      label: u.isActive ? l.usersBlock : l.usersUnblock,
                      icon: u.isActive
                          ? Icons.block
                          : Icons.check_circle_outline,
                      destructive: u.isActive,
                      onTap: () => _toggleBlock(u),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Yangi parol so'raydigan oyna (kamida 4 belgi).
Future<String?> askPassword(BuildContext context, {required String title}) {
  final l = AppL10n.of(context);
  final ctrl = TextEditingController();
  final form = GlobalKey<FormState>();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Form(
        key: form,
        child: AppTextField(
          controller: ctrl,
          label: l.profileNewPassword,
          required: true,
          autofocus: true,
          helper: l.passwordMin,
          validator: (v) => (v ?? '').length < 4 ? l.passwordMin : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l.commonCancel),
        ),
        TextButton(
          onPressed: () {
            if (form.currentState!.validate()) Navigator.pop(ctx, ctrl.text);
          },
          child: Text(l.commonSave),
        ),
      ],
    ),
  );
}

/// Foydalanuvchi formasi: yaratish va tahrirlash.
class UserFormScreen extends ConsumerStatefulWidget {
  const UserFormScreen({super.key, this.user});

  final User? user;

  @override
  ConsumerState<UserFormScreen> createState() => _UserFormScreenState();
}

class _UserFormScreenState extends ConsumerState<UserFormScreen>
    with SaveFormMixin {
  late final _name = TextEditingController(text: widget.user?.fullName);
  late final _phone = TextEditingController(
    text: phoneFieldText(widget.user?.phone),
  );
  final _password = TextEditingController();
  late Role? _role = widget.user?.role;
  late int? _filialId = widget.user?.filialId;

  bool get _isNew => widget.user == null;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  /// Rol filial qoidasiga ko'ra yuboriladigan filial.
  int? _filialFor(Role role, List<Filial> filials) {
    switch (role.filialRule) {
      case FilialRule.mainAuto:
        return filials.where((f) => f.isMain).firstOrNull?.id ?? 1;
      case FilialRule.secondaryRequired:
        return _filialId;
      case FilialRule.none:
        return null;
    }
  }

  Future<void> _save(List<Filial> filials) async {
    final role = _role!;
    final filial = _filialFor(role, filials);
    final repo = ref.read(usersRepositoryProvider);
    final ok = await runSave((key) async {
      if (_isNew) {
        await repo.create({
          'full_name': _name.text.trim(),
          'phone': phoneForApi(_phone.text),
          'password': _password.text,
          'role': role.apiValue,
          'filial_id': filial,
        }, key);
      } else {
        final u = widget.user!;
        await repo.update(u.id, {
          if (_name.text.trim() != u.fullName) 'full_name': _name.text.trim(),
          if (phoneForApi(_phone.text) != phoneForApi(u.phone ?? ''))
            'phone': phoneForApi(_phone.text),
          if (role != u.role || filial != u.filialId) ...{
            'role': role.apiValue,
            'filial_id': filial,
          },
        });
      }
    });
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _toggleBlock() async {
    final u = widget.user!;
    final l = AppL10n.of(context);
    if (u.isActive) {
      final yes = await confirmAction(
        context,
        title: l.usersBlock,
        body: l.usersBlockConfirm(u.fullName),
        confirmLabel: l.usersBlock,
        destructive: true,
      );
      if (!yes || !mounted) return;
    }
    final ok = await runAction(
      context,
      () => ref.read(usersRepositoryProvider).update(u.id, {
        'is_active': !u.isActive,
      }),
      success: l.commonSaved,
    );
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final filials = ref.watch(filialsProvider).value ?? const <Filial>[];
    final secondary = filials.where((f) => !f.isMain).toList();
    final main = filials.where((f) => f.isMain).firstOrNull;
    final rule = _role?.filialRule;
    return FormPage(
      title: _isNew ? l.usersNew : l.usersEditTitle,
      formKey: formKey,
      saving: saving,
      onSave: () => _save(filials),
      children: [
        AppTextField(
          controller: _name,
          label: l.usersFullName,
          required: true,
          serverError: err('full_name'),
        ),
        AppTextField(
          controller: _phone,
          label: l.usersPhone,
          required: true,
          helper: l.usersPhoneHelper,
          keyboardType: TextInputType.phone,
          inputFormatters: const [UzPhoneFormatter()],
          serverError: err('phone'),
          validator: (v) => isPhoneComplete(v ?? '')
              ? null
              : "Raqam to'liq emas: +998 90 123 45 67",
        ),
        if (_isNew)
          AppTextField(
            controller: _password,
            label: l.usersPassword,
            required: true,
            helper: l.passwordMin,
            serverError: err('password'),
            validator: (v) => (v ?? '').length < 4 ? l.passwordMin : null,
          ),
        AppDropdown<Role>(
          label: l.usersRole,
          required: true,
          value: _role,
          items: Role.values,
          itemLabel: (r) => roleLabel(l, r),
          serverError: err('role'),
          onChanged: (r) => setState(() {
            _role = r;
            if (r?.filialRule == FilialRule.secondaryRequired &&
                !secondary.any((f) => f.id == _filialId)) {
              _filialId = null;
            }
          }),
        ),
        if (rule == FilialRule.secondaryRequired)
          AppDropdown<int>(
            label: l.filialLabel,
            required: true,
            value: _filialId,
            items: [for (final f in secondary) f.id],
            itemLabel: (id) => secondary.firstWhere((f) => f.id == id).name,
            serverError: err('filial_id'),
            onChanged: (v) => setState(() => _filialId = v),
          )
        else if (rule == FilialRule.mainAuto)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: InputDecorator(
              decoration: InputDecoration(labelText: l.filialLabel),
              child: Text(l.usersFilialAuto(main?.name ?? '1')),
            ),
          ),
        if (!_isNew) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.key_outlined),
            label: Text(l.usersResetPassword),
            onPressed: () async {
              final p = await askPassword(context, title: l.usersResetPassword);
              if (p == null || !context.mounted) return;
              await runAction(
                context,
                () => ref
                    .read(usersRepositoryProvider)
                    .resetPassword(widget.user!.id, p),
                success: l.usersResetPasswordDone,
              );
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            icon: Icon(widget.user!.isActive ? Icons.block : Icons.check),
            style: widget.user!.isActive
                ? OutlinedButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error,
                  )
                : null,
            label: Text(widget.user!.isActive ? l.usersBlock : l.usersUnblock),
            onPressed: _toggleBlock,
          ),
        ],
      ],
    );
  }
}
