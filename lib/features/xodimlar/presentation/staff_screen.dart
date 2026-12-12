import 'package:flutter/cupertino.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/branch_repository.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../data/staff_repository.dart';
import '../domain/staff_models.dart';
import '../../../core/theme/tokens.dart';

class StaffScreen extends ConsumerStatefulWidget {
  const StaffScreen({super.key});

  @override
  ConsumerState<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends ConsumerState<StaffScreen> {
  int _branch = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final auth = ref.watch(authProvider);
    // Boshqaruvchi faqat o'z filiali xodimlarini ko'radi va faqat ishchilarni
    // qo'shadi/tahrirlaydi (boshqa boshqaruvchilarni emas).
    final manager = auth is AuthLoggedIn && auth.user.role == Role.boshqaruvchi;
    final source = manager ? branchStaffProvider : staffProvider;
    final staff = ref.watch(source);
    final depts = ref.watch(departmentsProvider).value ?? const <Department>[];

    GroupRow row(StaffMember m, {required String subtitle}) {
      final editable = !manager || m.role == Role.tikuvchi;
      return GroupRow(
        title: context.tr(m.fio),
        subtitle: subtitle,
        onTap: editable ? () => showStaffForm(context, member: m) : null,
        onLongPress: editable ? () => showStaffForm(context, member: m) : null,
      );
    }

    final branches = ref.watch(branchesProvider).value;
    final allBranches =
        auth is AuthLoggedIn &&
        (auth.user.role == Role.bos || auth.user.role == Role.admin);
    String branchText(StaffMember m) => m.branch == null || m.branch == 0
        ? ''
        : ' · ${branchName(context, m.branch!, branches)}';

    return AppShell(
      title: l.staff,
      activePath: Routes.staff,
      fab: FloatingActionButton.extended(
        onPressed: () => showStaffForm(context),
        icon: const Icon(CupertinoIcons.person_add),
        label: Text(l.addStaff),
      ),
      child: AsyncValueView(
        value: staff,
        onRetry: () => ref.invalidate(source),
        builder: (everyone) {
          // O'chirilgan (serverda bloklangan) xodimlar ro'yxatda ko'rinmaydi.
          final active = everyone.where((m) => m.active);
          final all = allBranches && _branch != 0
              ? active.where((m) => m.branch == _branch)
              : active;
          final heads = staffHeads(all);
          final workers = all.where((m) => m.role == Role.tikuvchi);
          final noDept = workers
              .where((m) => !depts.any((d) => d.id == m.departmentId))
              .toList();
          return PageList(
            onRefresh: () => ref.invalidate(source),
            withFab: true,
            spacing: 22,
            children: [
              if (allBranches && (branches?.length ?? 0) > 1)
                ChoiceGroup<int>(
                  choices: [
                    Choice(0, l.allBranches),
                    for (final b in branches!)
                      Choice(b.id, branchName(context, b.id, branches)),
                  ],
                  value: _branch,
                  onChanged: (v) => setState(() => _branch = v),
                ),
              if (all.isEmpty) const EmptyState(),
              if (heads.isNotEmpty)
                GroupSection(
                  children: [
                    for (final m in heads)
                      row(m, subtitle: roleLabel(l, m.role) + branchText(m)),
                  ],
                ),
              for (final d in depts)
                if (workers.where((m) => m.departmentId == d.id).toList()
                    case final list when list.isNotEmpty)
                  GroupSection(
                    title:
                        '${context.tr(d.fullName)} · ${context.l10n.workersCount(list.length)}',
                    children: [
                      for (final m in list)
                        row(
                          m,
                          subtitle: m.branch == null || m.branch == 0
                              ? roleLabel(l, m.role)
                              : branchName(context, m.branch!, branches),
                        ),
                    ],
                  ),
              if (noDept.isNotEmpty)
                GroupSection(
                  title: roleLabel(l, Role.tikuvchi),
                  children: [
                    for (final m in noDept)
                      row(m, subtitle: roleLabel(l, m.role) + branchText(m)),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

Future<void> showStaffForm(BuildContext context, {StaffMember? member}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _StaffForm(member: member),
    );

class _StaffForm extends ConsumerStatefulWidget {
  const _StaffForm({this.member});
  final StaffMember? member;

  @override
  ConsumerState<_StaffForm> createState() => _StaffFormState();
}

class _StaffFormState extends ConsumerState<_StaffForm> {
  late final _fio = TextEditingController(text: widget.member?.fio);
  late final _phone = TextEditingController(
    text: widget.member?.phone ?? '+998',
  );
  late final _salary = TextEditingController(
    text: widget.member?.monthlySalary == null
        ? ''
        : fmtNum(widget.member!.monthlySalary),
  );
  final _password = TextEditingController();
  late Role _role = widget.member?.role ?? Role.tikuvchi;
  late int? _dept = widget.member?.departmentId;
  late final bool _active = widget.member?.active ?? true;
  late int? _branch = widget.member?.branch ?? _ownBranch;

  bool get _api => ref.read(apiModeProvider);

  /// Filialga biriktirilgan bos bo'lmagan foydalanuvchi: xodim shu filialga
  /// qo'shiladi, boshqa filialni tanlab bo'lmaydi.
  int? get _ownBranch {
    final a = ref.read(authProvider);
    if (a is! AuthLoggedIn ||
        a.user.role == Role.bos ||
        a.user.role == Role.admin) {
      return null;
    }
    final b = a.user.branch;
    return b == null || b == 0 ? null : b;
  }

  /// Serverda: bosdan boshqa hamma xodimga filial (yoki "hamma filial").
  /// Demo'da: ishchi va boshqaruvchiga 1- yoki 2-filial.
  bool get _hasBranch => _api
      ? _role != Role.bos
      : (_role == Role.tikuvchi || _role == Role.boshqaruvchi);

  /// Formadagi qiymat: serverda 0 = hamma filial (null yuboriladi).
  int? get _branchValue => !_hasBranch
      ? null
      : _api
      ? (_branch == 0 ? null : _branch)
      : (_branch ?? 1);

  Future<void> _addBranch() async {
    final l = context.l10n;
    final name = await askText(
      context,
      title: l.addBranch,
      label: l.branchLabel,
    );
    if (name == null || name.trim().isEmpty || !mounted) return;
    try {
      final b = await addBranch(ref, name.trim());
      if (mounted) setState(() => _branch = b.id);
    } catch (e) {
      if (mounted) context.toastError(e);
    }
  }

  bool _busy = false;

  bool get _isNew => widget.member == null;

  @override
  void dispose() {
    _fio.dispose();
    _phone.dispose();
    _salary.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final salary = _normSalary(_salary.text);
    if (salary.isNotEmpty && !_salaryOk(salary)) {
      context.toast(context.l10n.invalidAmount);
      return;
    }
    setState(() => _busy = true);
    try {
      await ref
          .read(staffRepositoryProvider)
          .save(
            StaffMember(
              id: widget.member?.id ?? 0,
              fio: _fio.text.trim(),
              phone: _phone.text.trim(),
              role: _role,
              departmentId: _role == Role.tikuvchi || _role == Role.admin
                  ? _dept
                  : null,
              monthlySalary: salary.isEmpty ? null : salary,
              active: _active,
              branch: _branchValue,
            ),
            password: _password.text.isEmpty || _role == Role.tikuvchi
                ? null
                : _password.text,
          );
      if (!mounted) return;
      Navigator.pop(context);
      context.toast(context.l10n.saved);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final m = widget.member!;
    if (!await confirmDialog(
          context,
          l.deleteQuestionNamed(context.tr(m.fio)),
          confirmLabel: l.delete,
        ) ||
        !mounted) {
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(staffRepositoryProvider).delete(m.id);
      if (!mounted) return;
      Navigator.pop(context);
      context.toast(l.deleted);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() => resetStaffPassword(
    context,
    ref,
    widget.member!.id,
    title: context.l10n.resetPassword,
  );

  Future<void> _forceLogout() async {
    final l = context.l10n;
    final m = widget.member!;
    if (!await confirmDialog(
      context,
      l.forceLogoutQuestion(context.tr(m.fio)),
    )) {
      return;
    }
    try {
      await ref.read(staffRepositoryProvider).forceLogout(m.id);
      if (mounted) context.toast(l.done);
    } catch (e) {
      if (mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final depts = ref.watch(departmentsProvider).value ?? const [];
    final branches = ref.watch(branchesProvider).value;
    final auth = ref.watch(authProvider);
    final isBoss = auth is AuthLoggedIn && auth.user.role == Role.bos;
    final seesMoney = auth is AuthLoggedIn && auth.user.role.seesMoney;
    // Server: admin va boshqaruvchi faqat tikuvchi qo'shadi; parol tiklash va
    // majburan chiqarish — faqat bos.
    final roles = isBoss
        ? Role.values
        : [Role.tikuvchi, if (_role != Role.tikuvchi) _role];
    final logsIn = _role != Role.tikuvchi;
    final salaryText = _normSalary(_salary.text);
    final salaryBad = salaryText.isNotEmpty && !_salaryOk(salaryText);
    final valid =
        _fio.text.trim().length >= 3 &&
        (!logsIn || _phone.text.trim().length >= 13) &&
        (!logsIn || !_isNew || _password.text.length >= 8) &&
        (_role != Role.tikuvchi || _dept != null) &&
        !salaryBad;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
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
              _isNew ? l.addStaff : context.tr(widget.member!.fio),
              style: TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w700,
                color: context.appPalette.text,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            TextField(
              controller: _fio,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.fullName),
            ),
            const SizedBox(height: AppSpace.md),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.phone),
            ),
            const SizedBox(height: AppSpace.lg),
            Text(l.role, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSpace.md),
            ChoiceGroup<Role>(
              choices: [for (final r in roles) Choice(r, roleLabel(l, r))],
              value: _role,
              onChanged: (v) => setState(() => _role = v),
            ),
            if (_role == Role.tikuvchi || _role == Role.admin) ...[
              const SizedBox(height: AppSpace.lg),
              Text(
                l.department,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpace.md),
              ChoiceGroup<int>(
                choices: [
                  for (final d in depts) Choice(d.id, context.tr(d.fullName)),
                ],
                value: _dept,
                onChanged: (v) => setState(() => _dept = v),
              ),
            ],
            if (_hasBranch && _ownBranch == null) ...[
              const SizedBox(height: AppSpace.lg),
              Text(
                l.branchLabel,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpace.md),
              ChoiceGroup<int>(
                choices: _api
                    ? [
                        Choice(0, l.allBranches),
                        for (final b in branches ?? const <Branch>[])
                          Choice(b.id, branchName(context, b.id, branches)),
                      ]
                    : [
                        for (final b in const [1, 2]) Choice(b, l.branchN(b)),
                      ],
                value: _branch ?? (_api ? 0 : 1),
                onChanged: (v) => setState(() => _branch = v),
              ),
              if (_api && isBoss)
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _addBranch,
                    icon: const Icon(CupertinoIcons.add),
                    label: Text(l.addBranch),
                  ),
                ),
            ],
            const SizedBox(height: AppSpace.lg),
            if (seesMoney)
              TextField(
                controller: _salary,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9 .,]')),
                ],
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l.monthlySalary,
                  suffixText: l.som,
                  errorText: salaryBad ? l.invalidAmount : null,
                ),
              ),
            if (_isNew && logsIn) ...[
              const SizedBox(height: AppSpace.md),
              TextField(
                controller: _password,
                obscureText: true,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.password),
              ),
            ],
            if (!_isNew) ...[
              const SizedBox(height: AppSpace.sm),
              if (logsIn && isBoss)
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    OutlinedButton(
                      onPressed: _resetPassword,
                      child: Text(l.resetPassword),
                    ),
                    OutlinedButton(
                      onPressed: _forceLogout,
                      child: Text(l.forceLogout),
                    ),
                  ],
                ),
            ],
            const SizedBox(height: AppSpace.lg),
            AppButton(
              label: l.save,
              icon: CupertinoIcons.checkmark,
              busy: _busy,
              onPressed: valid ? _save : null,
            ),
            if (!_isNew) ...[
              const SizedBox(height: AppSpace.md),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: context.appPalette.danger,
                  side: BorderSide(color: context.appPalette.danger),
                ),
                onPressed: _busy ? null : _delete,
                icon: const Icon(CupertinoIcons.delete),
                label: Text(l.delete),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// "1 500 000,5" → "1500000.5": bo'shliqlar olinadi, vergul nuqtaga.
String _normSalary(String raw) =>
    raw.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.');

/// Oylik: manfiy bo'lmagan son (server `belgilangan_oylik` minimum 0).
bool _salaryOk(String s) => switch (Decimal.tryParse(s)) {
  final d? => d >= Decimal.zero,
  null => false,
};

/// Xodimga yangi parol (bos): so'raydi, kamida 8 belgi, serverga yuboradi.
Future<void> resetStaffPassword(
  BuildContext context,
  WidgetRef ref,
  int id, {
  required String title,
}) async {
  final l = context.l10n;
  final pw = await askText(context, title: title, label: l.newPassword);
  if (pw == null || !context.mounted) return;
  if (pw.length < 8) return context.toast(l.passwordMin8);
  try {
    await ref.read(staffRepositoryProvider).resetPassword(id, pw);
    if (context.mounted) context.toast(l.saved);
  } catch (e) {
    if (context.mounted) context.toastError(e);
  }
}
