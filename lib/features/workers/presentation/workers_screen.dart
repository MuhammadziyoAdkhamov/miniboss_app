import '../../../core/widgets/ios_kit.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/phone.dart';
import '../../../core/format/phone_input.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/filial_field.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/paged_list.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../core/widgets/search_row.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../theme/stage_style.dart';
import '../../../core/format/money.dart';
import '../../payroll/data/payroll_providers.dart';
import '../../payroll/presentation/payroll_detail_screen.dart';
import '../../payroll/domain/payroll.dart';
import '../domain/worker.dart';

/// Hodimlar (TZ 6.5): 8 lavozim chiplari, Faol/Bo'shagan.
class WorkersScreen extends ConsumerStatefulWidget {
  const WorkersScreen({super.key});

  @override
  ConsumerState<WorkersScreen> createState() => _WorkersScreenState();
}

class _WorkersScreenState extends ConsumerState<WorkersScreen> {
  String _q = '';
  Stage? _position;
  bool _active = true;

  Future<void> _open([Worker? w]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => WorkerFormScreen(worker: w)),
    );
    if (saved == true) invalidateLists(ref);
  }

  Future<void> _fire(Worker w) async {
    final l = AppL10n.of(context);
    final ok = await confirmAction(
      context,
      title: l.workerFire,
      body: l.workerFireConfirm(w.fullName),
      confirmLabel: l.workerFire,
      destructive: true,
    );
    if (!ok || !mounted) return;
    final done = await runAction(
      context,
      () => ref.read(workersRepositoryProvider).update(w.id, {
        'is_active': false,
      }),
      success: l.commonSaved,
    );
    if (done) invalidateLists(ref);
  }

  Future<void> _restore(Worker w) async {
    final l = AppL10n.of(context);
    final done = await runAction(
      context,
      () =>
          ref.read(workersRepositoryProvider).update(w.id, {'is_active': true}),
      success: l.commonSaved,
    );
    if (done) invalidateLists(ref);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final filial = ref.watch(selectedFilialProvider);
    final readOnly = ref.watch(readOnlyProvider(AppSection.workers));
    // Shu oy ishlagani — har qatorda o'ngda ko'rinadi.
    final month = ref
        .watch(payrollMonthProvider((apiMonth(today()), filial)))
        .value;
    final earned = {
      for (final r in month?.rows ?? const <PayrollRow>[]) r.workerId: r,
    };
    return SectionScaffold(
      section: AppSection.workers,
      title: l.sectionWorkers,
      fab: FloatingActionButton.extended(
        onPressed: () => _open(),
        icon: const Icon(Icons.person_add_alt),
        label: Text(l.commonAdd),
      ),
      body: Column(
        children: [
          SearchBarRow(
            onChanged: (v) => setState(() => _q = v),
            chips: [
              FilterOption(
                l.workerActive,
                _active,
                () => setState(() => _active = true),
              ),
              FilterOption(
                l.workerFired,
                !_active,
                () => setState(() => _active = false),
              ),
            ],
          ),
          // Kasblar bitta qatorda: pastga tushib ketmaydi, yonga suriladi
          // (barmoq, sichqoncha yoki pastdagi chiziq bilan).
          _StageFilterBar(
            allLabel: l.commonAll,
            selected: _position,
            onSelected: (s) => setState(() => _position = s),
          ),
          Expanded(
            child: QueryList<Worker>(
              query: PagedQuery('/workers', {
                'q': _q,
                'is_active': _active,
                'position': _position?.api,
                'filial_id': filial,
              }, Worker.fromJson),
              empty: EmptyState(
                text: l.workerEmpty,
                actionLabel: readOnly ? null : l.commonAdd,
                onAction: readOnly ? null : () => _open(),
              ),
              itemBuilder: (context, w) => GroupRow(
                icon: w.stage.icon,
                iconColor: w.isActive ? w.stage.color : kSkippedStageColor,
                title: w.fullName,
                subtitle: [
                  [
                    w.stage.position,
                    if ((w.phone ?? '').isNotEmpty) formatPhone(w.phone),
                    if (!w.isActive && w.firedAt != null)
                      l.workerFiredAt(formatDate(DateTime.parse(w.firedAt!))),
                  ].join(' · '),
                  if (earned[w.id] != null && earned[w.id]!.qty > 0)
                    'Bu oy: ${groupDigits(earned[w.id]!.qty)} dona\n'
                        '${formatSum(earned[w.id]!.earnedUzs)}',
                ].join('\n'),
                onTap: readOnly ? null : () => _open(w),
                onLongPress: readOnly
                    ? null
                    : () => showActionsSheet(
                        context,
                        title: w.fullName,
                        actions: [
                          LongPressAction(
                            label: l.commonEdit,
                            icon: Icons.edit_outlined,
                            onTap: () => _open(w),
                          ),
                          if (w.isActive)
                            LongPressAction(
                              label: l.workerFire,
                              icon: Icons.person_off_outlined,
                              destructive: true,
                              onTap: () => _fire(w),
                            )
                          else
                            LongPressAction(
                              label: l.workerRestore,
                              icon: Icons.person_outline,
                              onTap: () => _restore(w),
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

class WorkerFormScreen extends ConsumerStatefulWidget {
  const WorkerFormScreen({super.key, this.worker});

  final Worker? worker;

  @override
  ConsumerState<WorkerFormScreen> createState() => _WorkerFormScreenState();
}

class _WorkerFormScreenState extends ConsumerState<WorkerFormScreen>
    with SaveFormMixin {
  late final _name = TextEditingController(text: widget.worker?.fullName);
  late final _phone = TextEditingController(
    text: phoneFieldText(widget.worker?.phone),
  );
  late Stage? _position = widget.worker?.stage;
  late DateTime? _hired = widget.worker?.hiredAt == null
      ? today()
      : DateTime.parse(widget.worker!.hiredAt!);
  int? _filialPick;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = ref.read(workersRepositoryProvider);
    final filial = ref.read(createFilialProvider) ?? _filialPick;
    final phone = phoneForApi(_phone.text);
    final body = {
      'full_name': _name.text.trim(),
      'phone': phone.isEmpty ? null : phone,
      'position': _position!.api,
      'hired_at': _hired == null ? null : apiDate(_hired!),
    };
    final ok = await runSave((key) async {
      if (widget.worker == null) {
        await repo.create({...body, 'filial_id': filial}, key);
      } else {
        await repo.update(widget.worker!.id, body);
      }
    });
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return FormPage(
      title: widget.worker == null ? l.workerNew : l.workerEdit,
      formKey: formKey,
      saving: saving,
      onSave: _save,
      children: [
        if (widget.worker != null) _WorkerMonthCard(worker: widget.worker!),
        if (widget.worker == null)
          FilialFormField(
            value: _filialPick,
            onChanged: (v) => setState(() => _filialPick = v),
            serverError: err('filial_id'),
          ),
        AppTextField(
          controller: _name,
          label: l.usersFullName,
          required: true,
          serverError: err('full_name'),
        ),
        AppTextField(
          controller: _phone,
          label: l.usersPhone,
          keyboardType: TextInputType.phone,
          inputFormatters: const [UzPhoneFormatter()],
          serverError: err('phone'),
          validator: (v) =>
              phoneLocalDigits(v ?? '').isEmpty || isPhoneComplete(v ?? '')
              ? null
              : "Raqam to'liq emas: +998 90 123 45 67",
        ),
        AppDropdown<Stage>(
          label: l.workerPosition,
          required: true,
          value: _position,
          items: Stage.values,
          itemLabel: (s) => s.position,
          serverError: err('position'),
          onChanged: (v) => setState(() => _position = v),
        ),
        DateField(
          label: l.workerHired,
          required: false,
          value: _hired ?? today(),
          onChanged: (d) => setState(() => _hired = d),
        ),
      ],
    );
  }
}

/// Hodim kartasi: shu oy uchun dona, ish haqi, avans, qoldiq (TZ 6.5).
class _WorkerMonthCard extends ConsumerWidget {
  const _WorkerMonthCard({required this.worker});

  final Worker worker;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final month = DateTime(now.year, now.month);
    final async = ref.watch(
      workerPayrollProvider((worker.id, apiMonth(month))),
    );
    final s = async.value?.summary;
    if (s == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => PayrollDetailScreen(
              workerId: worker.id,
              name: worker.fullName,
              month: month,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(monthYear(month), style: theme.textTheme.titleMedium),
              ValueLine('Dona', groupDigits(s.qty)),
              ValueLine('Ishladi', formatSum(s.earnedUzs)),
              ValueLine('Avans', formatSum(s.advancesUzs)),
              ValueLine(
                'Qoldiq',
                formatSum(s.closingUzs),
                strong: true,
                color: s.closingUzs < 0 ? theme.colorScheme.error : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kasblar filtri: bitta qatorda ixcham rangli tugmalar. O'ngda yana
/// tugma bo'lsa chet xiralashadi va ">" ko'rinadi.
class _StageFilterBar extends StatefulWidget {
  const _StageFilterBar({
    required this.allLabel,
    required this.selected,
    required this.onSelected,
  });

  final String allLabel;
  final Stage? selected;
  final ValueChanged<Stage?> onSelected;

  @override
  State<_StageFilterBar> createState() => _StageFilterBarState();
}

class _StageFilterBarState extends State<_StageFilterBar> {
  final _ctrl = ScrollController();
  bool _more = true;

  @override
  void initState() {
    super.initState();
    _ctrl.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  void _update() {
    if (!_ctrl.hasClients) return;
    final more = _ctrl.position.extentAfter > 4;
    if (more != _more && mounted) setState(() => _more = more);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _next() => _ctrl.animateTo(
    (_ctrl.offset + 200).clamp(0, _ctrl.position.maxScrollExtent),
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final list = NotificationListener<ScrollMetricsNotification>(
      onNotification: (_) {
        _update();
        return false;
      },
      child: ListView(
        controller: _ctrl,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 40, 4),
        children: [
          _StagePill(
            label: widget.allLabel,
            icon: Icons.groups_outlined,
            color: scheme.primary,
            selected: widget.selected == null,
            onTap: () => widget.onSelected(null),
          ),
          for (final s in Stage.values)
            _StagePill(
              label: s.position,
              icon: s.icon,
              color: s.color,
              selected: widget.selected == s,
              onTap: () => widget.onSelected(s),
            ),
        ],
      ),
    );
    return SizedBox(
      height: 52,
      child: Stack(
        children: [
          ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (r) => LinearGradient(
              colors: [
                Colors.white,
                Colors.white,
                _more ? Colors.transparent : Colors.white,
              ],
              stops: const [0, 0.85, 1],
            ).createShader(r),
            child: list,
          ),
          if (_more)
            PositionedDirectional(
              end: 0,
              top: 0,
              bottom: 0,
              child: IconButton(
                tooltip: 'Yana',
                onPressed: _next,
                icon: Icon(Icons.chevron_right, color: scheme.outline),
              ),
            ),
        ],
      ),
    );
  }
}

class _StagePill extends StatelessWidget {
  const _StagePill({
    required this.label,
    required this.icon,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? Colors.white : color;
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: Material(
        color: selected ? color : color.withValues(alpha: 0.10),
        shape: StadiumBorder(
          side: BorderSide(color: color.withValues(alpha: selected ? 1 : 0.35)),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: fg),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    color: fg,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
