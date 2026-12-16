import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/idempotency.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/banners.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/paged_list.dart';
import '../../../data/repositories.dart';
import '../../../theme/stage_style.dart';
import '../../batches/data/batch_providers.dart';
import '../../batches/presentation/stage_sheets.dart';
import '../data/production_repository.dart';
import '../domain/production.dart';
import 'production_sheets.dart';
import 'stage_board_screen.dart';

enum _Range { today, yesterday, day, month }

/// Hodim sahifasi: chapda qo'lidagi ish, o'ngda bajarganlari.
class WorkerWorkScreen extends ConsumerStatefulWidget {
  const WorkerWorkScreen({
    super.key,
    required this.stage,
    required this.workerId,
  });

  final Stage stage;
  final int workerId;

  @override
  ConsumerState<WorkerWorkScreen> createState() => _WorkerWorkScreenState();
}

class _WorkerWorkScreenState extends ConsumerState<WorkerWorkScreen> {
  bool _done = false;
  _Range _range = _Range.today;
  DateTime _day = today();

  Stage get stage => widget.stage;

  (DateTime, DateTime) get _month {
    final t = today();
    return (DateTime(t.year, t.month), DateTime(t.year, t.month + 1, 0));
  }

  (DateTime, DateTime) get _period {
    final t = today();
    final y = DateTime(t.year, t.month, t.day - 1);
    return switch (_range) {
      _Range.today => (t, t),
      _Range.yesterday => (y, y),
      _Range.day => (_day, _day),
      _Range.month => _month,
    };
  }

  Future<void> _refresh() async {
    refreshProduction(ref);
    await ref.read(stageBoardProvider(stage).future);
  }

  Future<void> _after(Future<bool> action) async {
    if (await action && mounted) refreshProduction(ref);
  }

  void _show(_Range r) => setState(() {
    _done = true;
    _range = r;
  });

  Future<void> _pickDay() async {
    final d = await pickIosDate(context, _day);
    if (d == null || !mounted) return;
    setState(() {
      _day = DateTime(d.year, d.month, d.day);
      _range = _Range.day;
    });
  }

  Future<void> _startCut(CutJob j) async {
    final ok = await runAction(
      context,
      () => ref
          .read(productionRepositoryProvider)
          .start(
            stage: Stage.bichuv,
            workerId: widget.workerId,
            batchId: j.batchId,
            date: today(),
            key: newIdempotencyKey(),
          ),
      success: "Jarayonga o'tdi",
    );
    if (ok && mounted) refreshProduction(ref);
  }

  Future<void> _openBatch(int id) async {
    await context.push('/batches/$id');
    if (mounted) refreshProduction(ref);
  }

  Future<void> _delete(WorkerWork w) async {
    final ok = await confirmAction(
      context,
      title: "Yozuv o'chirilsinmi?",
      body:
          '${w.modelName}, ${groupDigits(w.work.qty)} dona. '
          'Ish haqidan ${formatSum(w.work.amountUzs)} ayiriladi.',
      confirmLabel: "O'chirish",
      destructive: true,
    );
    if (!ok || !mounted) return;
    final deleted = await runAction(
      context,
      () => ref.read(batchesRepositoryProvider).deleteWork(w.work.id),
      success: "O'chirildi",
    );
    if (deleted && mounted) refreshProduction(ref);
  }

  void _workActions(WorkerWork w) => showActionsSheet(
    context,
    title: '${w.modelName} · ${groupDigits(w.work.qty)} dona',
    actions: [
      LongPressAction(
        label: 'Tahrirlash',
        icon: CupertinoIcons.pencil,
        onTap: () => _after(showEditWorkSheet(context, work: w.work)),
      ),
      LongPressAction(
        label: "O'chirish",
        icon: CupertinoIcons.trash,
        destructive: true,
        onTap: () => _delete(w),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final readOnly = ref.watch(readOnlyProvider(AppSection.production));
    final board = ref.watch(stageBoardProvider(stage));
    final worker = board.value
        ?.where((w) => w.workerId == widget.workerId)
        .firstOrNull;
    final isCut = stage == Stage.bichuv;
    return Scaffold(
      appBar: AppBar(
        title: Text(worker?.fullName ?? 'Hodim'),
        actions: const [WorkHelpButton()],
      ),
      floatingActionButton: readOnly || isCut || worker == null
          ? null
          : FloatingActionButton.extended(
              heroTag: 'worker_${widget.workerId}',
              backgroundColor: stage.color,
              foregroundColor: Colors.white,
              icon: const Icon(CupertinoIcons.add),
              label: const Text(
                'Ish berish',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
              ),
              onPressed: () => _after(
                showGiveSheet(context, stage: stage, workerId: widget.workerId),
              ),
            ),
      body: Column(
        children: [
          const OfflineBanner(),
          if (readOnly) const ReadOnlyBanner(),
          Expanded(
            child: AsyncBody<List<WorkerRow>>(
              value: board,
              onRetry: _refresh,
              data: (_) => worker == null
                  ? const EmptyState(
                      text: "Bu hodim bo'limda topilmadi",
                      icon: CupertinoIcons.person,
                    )
                  : LayoutBuilder(
                      builder: (context, c) => c.maxWidth >= 840
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: _held(worker, readOnly, true)),
                                Expanded(child: _finished(readOnly, true)),
                              ],
                            )
                          : _done
                          ? _finished(readOnly, false)
                          : _held(worker, readOnly, false),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _header(bool wide) => [
    _Header(
      stage: stage,
      workerId: widget.workerId,
      month: _month,
      onToday: () => _show(_Range.today),
      onMonth: () => _show(_Range.month),
    ),
    const SizedBox(height: 14),
    if (!wide) ...[
      SizedBox(
        width: double.infinity,
        child: CupertinoSlidingSegmentedControl<bool>(
          groupValue: _done,
          onValueChanged: (v) => setState(() => _done = v ?? false),
          children: {
            for (final (v, t) in const [
              (false, 'Jarayonda'),
              (true, 'Bajarilgan'),
            ])
              v: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  t,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          },
        ),
      ),
      const SizedBox(height: 14),
    ],
  ];

  Widget _scroll(String key, List<Widget> children) => RefreshIndicator(
    onRefresh: _refresh,
    child: ListView(
      key: PageStorageKey(key),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
      children: children,
    ),
  );

  /// Chap: hodim qo'lidagi ish.
  Widget _held(WorkerRow w, bool readOnly, bool wide) {
    final theme = Theme.of(context);
    final models = ref.watch(activeModelsProvider).value ?? const [];
    int qtyOf(List<ModelQty> l, int id) =>
        l.where((e) => e.modelId == id).fold(0, (a, e) => a + e.qty);
    final isCut = stage == Stage.bichuv;
    final empty = isCut ? w.cutJobs.isEmpty : w.heldByModel.isEmpty;
    return _scroll('held', [
      ..._header(wide),
      if (wide) ...[
        Text('Jarayonda', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
      ],
      if (empty)
        _Nothing(
          icon: stage.icon,
          color: stage.color,
          title: "Qo'lida hozir ish yo'q",
          hint: readOnly
              ? null
              : isCut
              ? 'Bo\'lim ekranidagi "Yangi bichuv" orqali ish beriladi'
              : 'Pastdagi "Ish berish" tugmasini bosing',
        ),
      if (isCut)
        for (final j in w.cutJobs)
          _CutCard(
            job: j,
            readOnly: readOnly,
            onStart: () => _startCut(j),
            onOpen: () => _openBatch(j.batchId),
          )
      else
        for (final m in w.heldByModel)
          _HeldCard(
            stage: stage,
            label: m.label,
            given: qtyOf(w.givenByModel, m.modelId),
            inProcess: qtyOf(w.inProcessByModel, m.modelId),
            rate: models
                .where((x) => x.id == m.modelId)
                .firstOrNull
                ?.stageOf(stage)
                ?.rateUzs,
            onDone: readOnly
                ? null
                : () => _after(
                    showFinishSheet(
                      context,
                      stage: stage,
                      worker: w,
                      modelId: m.modelId,
                    ),
                  ),
            onStart: readOnly
                ? null
                : () => _after(
                    showStartSheet(
                      context,
                      stage: stage,
                      worker: w,
                      modelId: m.modelId,
                    ),
                  ),
          ),
      if (!readOnly && !isCut && !empty)
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: theme.colorScheme.error,
            minimumSize: const Size.fromHeight(52),
          ),
          icon: const Icon(CupertinoIcons.arrow_uturn_left, size: 20),
          label: const Text('Ishni qaytarib olish'),
          onPressed: () =>
              _after(showUndoSheet(context, stage: stage, worker: w)),
        ),
    ]);
  }

  /// O'ng: hodim bajargan ish, kun bo'yicha.
  Widget _finished(bool readOnly, bool wide) {
    final theme = Theme.of(context);
    final (from, to) = _period;
    final value = ref.watch(workerWorksProvider((widget.workerId, from, to)));
    final isMonth = _range == _Range.month;
    return _scroll('done', [
      if (!wide) ..._header(false),
      if (wide) ...[
        Text('Bajarilgan', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
      ],
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (r, t) in [
            (_Range.today, 'Bugun'),
            (_Range.yesterday, 'Kecha'),
            (_Range.day, _range == _Range.day ? formatDate(_day) : 'Sana'),
            (_Range.month, 'Shu oy'),
          ])
            ChoiceChip(
              label: Text(t, style: const TextStyle(fontSize: 17)),
              showCheckmark: false,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              selected: _range == r,
              selectedColor: stage.color.withValues(alpha: 0.2),
              onSelected: (_) =>
                  r == _Range.day ? _pickDay() : setState(() => _range = r),
            ),
        ],
      ),
      const SizedBox(height: 12),
      if (value.hasError)
        ErrorState(error: value.error!, onRetry: _refresh)
      else if (!value.hasValue)
        const Padding(
          padding: EdgeInsets.all(40),
          child: Center(child: CircularProgressIndicator()),
        )
      else ...[
        Text(
          isMonth ? monthYear(from) : dayHeading(from),
          style: theme.textTheme.bodyLarge,
        ),
        Text(
          'Jami: ${_totals(value.requireValue)}',
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        if (value.requireValue.isEmpty)
          _Nothing(
            icon: CupertinoIcons.checkmark_circle,
            color: theme.colorScheme.outline,
            title: 'Bajarilgan ish yozilmagan',
          ),
        for (final g in groupByModel(value.requireValue))
          _DoneCard(
            works: g,
            stage: stage,
            showDate: isMonth,
            onOpen: (w) => _openBatch(w.work.batchId),
            onActions: readOnly ? null : _workActions,
          ),
      ],
    ]);
  }
}

int _qty(List<WorkerWork> l) => l.fold(0, (a, w) => a + w.work.qty);
int _sum(List<WorkerWork> l) => l.fold(0, (a, w) => a + w.work.amountUzs);
String _totals(List<WorkerWork> l) =>
    '${groupDigits(_qty(l))} dona · ${formatSum(_sum(l))}';

/// Bugun va shu oy: dona va pul. Bosilsa yozuvlari ochiladi.
class _Header extends ConsumerWidget {
  const _Header({
    required this.stage,
    required this.workerId,
    required this.month,
    required this.onToday,
    required this.onMonth,
  });

  final Stage stage;
  final int workerId;
  final (DateTime, DateTime) month;
  final VoidCallback onToday;
  final VoidCallback onMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref
        .watch(workerWorksProvider((workerId, month.$1, month.$2)))
        .value;
    final day = apiDate(today());
    final now = all?.where((w) => w.work.date == day).toList();
    return Row(
      children: [
        Expanded(
          child: _HeaderTile(
            title: 'Bugun',
            works: now,
            color: stage.color,
            onTap: onToday,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _HeaderTile(
            title: 'Shu oy',
            works: all,
            color: stage.color,
            onTap: onMonth,
          ),
        ),
      ],
    );
  }
}

class _HeaderTile extends StatelessWidget {
  const _HeaderTile({
    required this.title,
    required this.works,
    required this.color,
    required this.onTap,
  });

  final String title;
  final List<WorkerWork>? works;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final list = works;
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 4),
              FittedBox(
                child: Text(
                  list == null ? '—' : '${groupDigits(_qty(list))} dona',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
              FittedBox(
                child: Text(
                  list == null ? '—' : formatSum(_sum(list)),
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartadagi katta tugmalar.
const _buttonSize = Size.fromHeight(54);
const _buttonText = TextStyle(fontSize: 18, fontWeight: FontWeight.w700);

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}

class _HeldCard extends StatelessWidget {
  const _HeldCard({
    required this.stage,
    required this.label,
    required this.given,
    required this.inProcess,
    required this.rate,
    required this.onDone,
    required this.onStart,
  });

  final Stage stage;
  final String label;
  final int given;
  final int inProcess;

  /// Bir dona narxi; model topilmasa `null`.
  final int? rate;
  final VoidCallback? onDone;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = given + inProcess;
    final r = rate;
    return _Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Model: $label', style: theme.textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(
              '${groupDigits(total)} dona',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: stage.color,
              ),
            ),
            if (given > 0)
              Text(
                inProcess > 0
                    ? '${groupDigits(inProcess)} ta boshlagan, '
                          '${groupDigits(given)} ta hali boshlamagan'
                    : 'Hali boshlamagan',
                style: theme.textTheme.bodyLarge,
              ),
            if (r != null)
              Text(
                'Tugatsa: ${groupDigits(total)} × ${groupDigits(r)} = '
                '${formatSum(total * r)}',
                style: theme.textTheme.bodyLarge,
              ),
            if (onDone != null) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  if (given > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: _buttonSize,
                          foregroundColor: stage.color,
                          side: BorderSide(color: stage.color, width: 1.5),
                          textStyle: _buttonText,
                        ),
                        onPressed: onStart,
                        child: const FittedBox(child: Text('Boshladi')),
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: _buttonSize,
                        backgroundColor: stage.color,
                        textStyle: _buttonText,
                      ),
                      onPressed: onDone,
                      child: const FittedBox(child: Text('Bajarildi')),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CutCard extends StatelessWidget {
  const _CutCard({
    required this.job,
    required this.readOnly,
    required this.onStart,
    required this.onOpen,
  });

  final CutJob job;
  final bool readOnly;
  final VoidCallback onStart;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Stage.bichuv.color;
    return _Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Model: ${job.modelName ?? 'tanlanmagan'}',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              [
                job.code,
                formatKg(job.kg),
                job.cutQty > 0
                    ? '${groupDigits(job.cutQty)} dona bichildi'
                    : job.started
                    ? 'jarayonda'
                    : 'boshlanmagan',
              ].join(' · '),
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                if (!readOnly && !job.started) ...[
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: _buttonSize,
                        foregroundColor: color,
                        side: BorderSide(color: color, width: 1.5),
                        textStyle: _buttonText,
                      ),
                      onPressed: onStart,
                      child: const FittedBox(child: Text('Boshladi')),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: _buttonSize,
                      backgroundColor: color,
                      textStyle: _buttonText,
                    ),
                    onPressed: onOpen,
                    child: const FittedBox(child: Text('Ochish')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Bitta model: jami va har yozuv (soat, dona, pul, qayerga o'tdi).
class _DoneCard extends StatelessWidget {
  const _DoneCard({
    required this.works,
    required this.stage,
    required this.showDate,
    required this.onOpen,
    required this.onActions,
  });

  final List<WorkerWork> works;
  final Stage stage;
  final bool showDate;
  final void Function(WorkerWork) onOpen;
  final void Function(WorkerWork)? onActions;

  /// Soat; yozuv boshqa kuni kiritilgan bo'lsa, shu ham aytiladi.
  String _when(WorkerWork w) {
    final at = w.createdAt?.toLocal();
    final day = parseApiDate(w.work.date);
    final date = day == null ? w.work.date : formatDate(day);
    if (at == null) return date;
    final full = formatDateTime(at);
    if (apiDate(at) != w.work.date) return '$date (kiritildi: $full)';
    return showDate ? full : full.substring(full.length - 5);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actions = onActions;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Model: ${works.first.modelName}',
                  style: theme.textTheme.titleLarge,
                ),
                Text(
                  _totals(works),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: stage.color,
                  ),
                ),
              ],
            ),
          ),
          for (final w in works) ...[
            const Divider(height: 1, indent: 16),
            ListTile(
              minTileHeight: 60,
              title: Text(
                '${groupDigits(w.work.qty)} × '
                '${groupDigits(w.work.rateUzs)} = '
                '${formatSum(w.work.amountUzs)}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Text(
                [
                  _when(w),
                  if (w.work.kind != stage) w.work.kind.title,
                  if (w.next != null) '→ ${w.next!.title}',
                ].join(' · '),
                style: const TextStyle(fontSize: 16),
              ),
              trailing: actions == null
                  ? null
                  : IconButton(
                      tooltip: "Tahrirlash yoki o'chirish",
                      icon: const Icon(CupertinoIcons.ellipsis),
                      onPressed: () => actions(w),
                    ),
              onTap: () => onOpen(w),
              onLongPress: actions == null ? null : () => actions(w),
            ),
          ],
        ],
      ),
    );
  }
}

class _Nothing extends StatelessWidget {
  const _Nothing({
    required this.icon,
    required this.color,
    required this.title,
    this.hint,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 8),
    child: Column(
      children: [
        Icon(icon, color: color, size: 56),
        const SizedBox(height: 12),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        if (hint != null) ...[
          const SizedBox(height: 6),
          Text(
            hint!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    ),
  );
}
