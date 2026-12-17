import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/idempotency.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/banners.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/ios_kit.dart';
import '../../../core/widgets/paged_list.dart';
import '../../../core/widgets/photo_pick.dart';
import '../../../data/repositories.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart' hide Avatar;
import '../../../theme/tokens.dart';
import '../../batches/data/batch_providers.dart';
import '../../batches/presentation/stage_sheets.dart';
import '../../models/model_label.dart';
import '../../models/presentation/models_screen.dart' show ModelThumb;
import '../data/production_repository.dart';
import '../domain/production.dart';
import 'add_cut_screen.dart';
import 'parts_card.dart';
import 'stage_board_screen.dart';
import 'work_sheets.dart';

enum _Range { today, yesterday, day, month }

/// Hodim sahifasi: "Jarayonda" va "Bajarilgan". Hamma bo'limda bir xil:
/// "Model qo'shish" ishni jarayonga qo'yadi, "Sanash" uni bajarilganga
/// o'tkazadi.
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
  _Range _range = _Range.month;
  DateTime _day = today();

  Stage get stage => widget.stage;
  bool get _isCut => stage == Stage.bichuv;

  /// Model nomi rangi bilan.
  String _name(WorkerWork w) => w.cloth.isEmpty
      ? ref.read(modelLabelProvider)(w.modelId, w.modelName)
      : '${w.modelName}, ${w.cloth}';

  LongPressAction _fixAction(List<int> batchIds, int? modelId, String cloth) =>
      LongPressAction(
        label: 'Model yoki rangni tuzatish',
        icon: CupertinoIcons.paintbrush,
        onTap: () => _after(
          showFixSheet(
            context,
            stage: stage,
            batchIds: batchIds,
            modelId: modelId,
            cloth: cloth,
          ),
        ),
      );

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
    if (!await action || !mounted) return;
    refreshProduction(ref);
    // Boshliqdagi bichuvlar ro'yxati va mato qoldig'i ham o'zgaradi.
    ref.invalidate(openBatchesProvider);
    ref.invalidate(rawInStockProvider);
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

  // ---- Bajarilgan yozuv ----

  Future<bool> _deleteWork(WorkerWork w) async {
    final ok = await confirmAction(
      context,
      title: "Yozuv o'chirilsinmi?",
      body:
          '${_name(w)}, ${groupDigits(w.work.qty)} dona'
          '${w.brak > 0 ? ' va ${groupDigits(w.brak)} ta brak' : ''}. '
          'Ish haqidan ${formatSum(w.work.amountUzs)} ayiriladi.',
      confirmLabel: "O'chirish",
      destructive: true,
    );
    if (!ok || !mounted) return false;
    return runAction(
      context,
      () => ref.read(batchesRepositoryProvider).deleteWork(w.work.id),
      success: "O'chirildi",
    );
  }

  void _workActions(WorkerWork w) => showActionsSheet(
    context,
    title: '${_name(w)} · ${groupDigits(w.work.qty)} dona',
    actions: [
      LongPressAction(
        label: 'Tahrirlash',
        icon: CupertinoIcons.pencil,
        onTap: () => _after(showEditWorkSheet(context, work: w.work)),
      ),
      _fixAction([w.work.batchId], w.modelId, w.cloth),
      LongPressAction(
        label: "O'chirish",
        icon: CupertinoIcons.trash,
        destructive: true,
        onTap: () => _after(_deleteWork(w)),
      ),
    ],
  );

  // ---- Jarayondagi bichuv ----

  Future<bool> _closeCut(CutJob j) async {
    final left = j.left ?? 0;
    final ok = await confirmAction(
      context,
      title: 'Bichuv tugatilsinmi?',
      body: [
        '${j.label ?? j.code}: ${groupDigits(j.cutQty)} dona chiqdi.',
        if (left > 0)
          'Qolgan ${groupDigits(left)} ta yopiladi, brak yozilmaydi.',
      ].join(' '),
      confirmLabel: 'Tugatish',
    );
    if (!ok || !mounted) return false;
    return runAction(
      context,
      () => ref
          .read(batchesRepositoryProvider)
          .closeCut(j.batchId, newIdempotencyKey()),
      success: 'Bichuv tugadi',
    );
  }

  Future<bool> _deleteCut(CutJob j) async {
    final ok = await confirmAction(
      context,
      title: "Ish o'chirilsinmi?",
      body:
          '${j.label ?? 'Model tanlanmagan'}, ${formatKg(j.kg)}. '
          'Mato omborga qaytadi.',
      confirmLabel: "O'chirish",
      destructive: true,
    );
    if (!ok || !mounted) return false;
    return runAction(
      context,
      () => ref.read(batchesRepositoryProvider).delete(j.batchId),
      success: "O'chirildi, mato omborga qaytdi",
    );
  }

  void _cutActions(CutJob j) => showActionsSheet(
    context,
    title: j.label ?? 'Model tanlanmagan',
    actions: [
      _fixAction([j.batchId], j.modelId, j.cloth),
      LongPressAction(
        label: "Sonini o'zgartirish",
        icon: CupertinoIcons.pencil,
        onTap: () => _after(showPlanSheet(context, job: j)),
      ),
      if (j.cutQty > 0)
        LongPressAction(
          label: 'Tugatish',
          icon: CupertinoIcons.checkmark_circle,
          onTap: () => _after(_closeCut(j)),
        )
      else
        LongPressAction(
          label: "O'chirish",
          icon: CupertinoIcons.trash,
          destructive: true,
          onTap: () => _after(_deleteCut(j)),
        ),
    ],
  );

  void _heldActions(WorkerRow w, ModelQty m) => showActionsSheet(
    context,
    title: '${m.label} · ${groupDigits(m.qty)} dona',
    actions: [
      LongPressAction(
        label: 'Ishni qaytarish',
        icon: CupertinoIcons.arrow_uturn_left,
        onTap: () =>
            _after(showReturnSheet(context, stage: stage, worker: w, model: m)),
      ),
      if (m.batchIds.isNotEmpty) _fixAction(m.batchIds, m.modelId, m.cloth),
    ],
  );

  void _add(WorkerRow w) => _after(
    _isCut
        ? showAddCutScreen(context, worker: w)
        : showStartSheet(context, stage: stage, worker: w),
  );

  void _count(WorkerRow w, ModelQty m) =>
      _after(showCountSheet(context, stage: stage, worker: w, model: m));

  @override
  Widget build(BuildContext context) {
    final readOnly = ref.watch(readOnlyProvider(AppSection.production));
    final board = ref.watch(stageBoardProvider(stage));
    final worker = board.value
        ?.where((w) => w.workerId == widget.workerId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(
        title: Text(worker?.fullName ?? 'Hodim'),
        actions: const [WorkHelpButton()],
      ),
      // Asosiy ish bitta: katta tugma doim ko'rinib turadi.
      bottomNavigationBar: readOnly || worker == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(60),
                    backgroundColor: stage.color,
                    foregroundColor: Colors.white,
                    textStyle: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  icon: const Icon(CupertinoIcons.add),
                  label: const Text("Model qo'shish"),
                  onPressed: () => _add(worker),
                ),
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
                                Expanded(
                                  child: _finished(worker, readOnly, true),
                                ),
                              ],
                            )
                          : _done
                          ? _finished(worker, readOnly, false)
                          : _held(worker, readOnly, false),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  int _heldCount(WorkerRow w) =>
      _isCut ? w.cutJobs.length : w.heldByModel.length;

  List<Widget> _header(WorkerRow w, bool wide) {
    final (from, to) = _period;
    final done = ref
        .watch(workerWorksProvider((widget.workerId, from, to)))
        .value
        ?.length;
    return [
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
          child: AppSegmented<bool>(
            groupValue: _done,
            onValueChanged: (v) => setState(() => _done = v ?? false),
            children: {
              for (final (v, t) in [
                (false, 'Jarayonda (${_heldCount(w)})'),
                (true, 'Bajarilgan${done == null ? '' : ' ($done)'}'),
              ])
                v: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      t,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            },
          ),
        ),
        const SizedBox(height: 14),
      ],
    ];
  }

  Widget _scroll(String key, List<Widget> children) => RefreshIndicator(
    onRefresh: _refresh,
    child: ListView(
      key: PageStorageKey(key),
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
      children: children,
    ),
  );

  /// Hodim qo'lidagi ish: har kartada bitta asosiy tugma, "Sanash".
  Widget _held(WorkerRow w, bool readOnly, bool wide) {
    final theme = Theme.of(context);
    final models = ref.watch(activeModelsProvider).value ?? const [];
    String? photo(int? id) => models
        .where((m) => m.id == id)
        .map((m) => m.thumbUrl ?? m.photoUrl)
        .firstOrNull;
    return _scroll('held', [
      ..._header(w, wide),
      if (wide) ...[
        Text('Jarayonda', style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
      ],
      if (_heldCount(w) == 0)
        _Nothing(
          icon: stage.icon,
          color: stage.color,
          title: "Qo'lida hozir ish yo'q",
          hint: readOnly ? null : 'Pastdagi "Model qo\'shish" tugmasini bosing',
        ),
      if (_isCut)
        for (final j in w.cutJobs)
          _WorkCard(
            stage: stage,
            photo: j.thumbUrl ?? photo(j.modelId),
            fullPhoto: j.photoUrl,
            title: j.label ?? 'Model tanlanmagan',
            qty: j.left ?? j.planQty,
            lines: [
              ('Mato', [?j.material, formatKg(j.kg)].join(' · ')),
              if (j.planQty != null && (j.cutQty > 0 || j.brakQty > 0))
                ('Kutilgan', '${groupDigits(j.planQty!)} dona'),
              if (j.cutQty > 0) ('Sanaldi', '${groupDigits(j.cutQty)} dona'),
              if (j.brakQty > 0) ('Brak', '${groupDigits(j.brakQty)} dona'),
            ],
            onCount: readOnly
                ? null
                : () => _after(showCountCutSheet(context, worker: w, job: j)),
            onMore: readOnly ? null : () => _cutActions(j),
          )
      else ...[
        // Bir nechta model qo'lda: hammasini bittada sanab olish.
        if (!readOnly && w.heldByModel.where((m) => m.qty > 0).length >= 2)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FilledButton.tonalIcon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              icon: const Icon(CupertinoIcons.checkmark_circle),
              label: const Text(
                'Bir nechtasini sanab oldim',
                style: TextStyle(fontSize: 18),
              ),
              onPressed: () =>
                  _after(showBulkCountSheet(context, stage: stage, worker: w)),
            ),
          ),
        for (final m in w.heldByModel)
          _WorkCard(
            stage: stage,
            photo: photo(m.modelId),
            title: m.label,
            qty: m.qty,
            lines: const [],
            onCount: readOnly ? null : () => _count(w, m),
            onMore: readOnly ? null : () => _heldActions(w, m),
          ),
      ],
      ..._parts(w, readOnly),
    ]);
  }

  /// Shu oyda qismlab (K, I, F) tikilgan modellar.
  List<Widget> _parts(WorkerRow w, bool readOnly) {
    final value = ref.watch(workerPartsProvider((widget.workerId, stage)));
    final cards = value.value;
    if (value.hasError && cards == null) {
      return [ErrorState(error: value.error!, onRetry: _refresh)];
    }
    if (cards == null || cards.isEmpty) return const [];
    // Shu model va rang hodim qo'lida bo'lsa, qism shu yerdan qo'shiladi.
    VoidCallback? add(PartCard c) {
      if (_isCut) {
        final j = w.cutJobs
            .where((j) => workKey(j.modelId ?? 0, j.cloth) == c.key)
            .firstOrNull;
        return j == null
            ? null
            : () => _after(showCountCutSheet(context, worker: w, job: j));
      }
      final m = w.heldByModel.where((m) => m.key == c.key).firstOrNull;
      return m == null ? null : () => _count(w, m);
    }

    return [
      const SizedBox(height: 8),
      Text('Qismlar, shu oy', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      for (final c in cards)
        PartsCard(
          card: c,
          stage: stage,
          onAdd: readOnly ? null : add(c),
          onEntries: () =>
              _after(showPartEntries(context, card: c, readOnly: readOnly)),
        ),
    ];
  }

  /// Hodim bajargan ish.
  Widget _finished(WorkerRow w, bool readOnly, bool wide) {
    final theme = Theme.of(context);
    final (from, to) = _period;
    final value = ref.watch(workerWorksProvider((widget.workerId, from, to)));
    final models = ref.watch(activeModelsProvider).value ?? const [];
    final isMonth = _range == _Range.month;
    return _scroll('done', [
      if (!wide) ..._header(w, false),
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
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
              selected: _range == r,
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
          unbroken('Jami: ${_totals(value.requireValue)}'),
          style: theme.textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        if (value.requireValue.isEmpty)
          _Nothing(
            icon: CupertinoIcons.checkmark_circle,
            color: theme.colorScheme.outline,
            title: 'Bajarilgan ish yozilmagan',
          ),
        for (final x in value.requireValue)
          _DoneCard(
            work: x,
            stage: stage,
            title: x.cloth.isEmpty
                ? ref.watch(modelLabelProvider)(x.modelId, x.modelName)
                : '${x.modelName}, ${x.cloth}',
            photo: models
                .where((m) => m.id == x.modelId)
                .map((m) => m.thumbUrl ?? m.photoUrl)
                .firstOrNull,
            onActions: readOnly ? null : () => _workActions(x),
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
                  list == null ? '…' : '${groupDigits(_qty(list))} dona',
                  style: TextStyle(
                    fontSize: AppFont.headline,
                    fontWeight: FontWeight.w800,
                    color: context.inkOf(color),
                  ),
                ),
              ),
              FittedBox(
                child: Text(
                  list == null ? '…' : formatSum(_sum(list)),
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

/// Jarayondagi bitta ish: rasm, model, dona va "Sanash".
class _WorkCard extends StatelessWidget {
  const _WorkCard({
    required this.stage,
    required this.photo,
    this.fullPhoto,
    required this.title,
    required this.qty,
    required this.lines,
    required this.onCount,
    required this.onMore,
  });

  final Stage stage;
  final String? photo;

  /// Bosilsa butun ekranda ochiladigan rasm (bichuv rasmi).
  final String? fullPhoto;
  final String title;

  /// Qolgan dona; eski ishda kutilgan son yo'q.
  final int? qty;
  final List<(String, String)> lines;
  final VoidCallback? onCount;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final full = fullPhoto;
    return _Card(
      child: InkWell(
        onLongPress: onMore,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  GestureDetector(
                    onTap: full == null
                        ? null
                        : () => showPhotoFullscreen(context, full),
                    child: ModelThumb(url: photo, size: 64),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        Text(
                          qty == null
                              ? 'Soni yozilmagan'
                              : unbroken('${groupDigits(qty!)} dona'),
                          style: TextStyle(
                            fontSize: qty == null
                                ? AppFont.bodyLarge
                                : AppFont.headline,
                            fontWeight: FontWeight.w800,
                            color: context.inkOf(stage.color),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onMore != null)
                    IconButton(
                      tooltip: 'Boshqa amallar',
                      icon: const Icon(CupertinoIcons.ellipsis),
                      onPressed: onMore,
                    ),
                ],
              ),
              if (lines.isNotEmpty) const SizedBox(height: AppSpace.sm),
              for (final (k, v) in lines)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ValueLine(k, v),
                ),
              if (onCount != null) ...[
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: _buttonSize,
                      backgroundColor: stage.color,
                      foregroundColor: Colors.white,
                      textStyle: _buttonText,
                    ),
                    onPressed: onCount,
                    child: const Text('Sanash'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Bajarilgan bitta yozuv: model, dona, brak, qayerga o'tdi, puli.
class _DoneCard extends StatelessWidget {
  const _DoneCard({
    required this.work,
    required this.stage,
    required this.title,
    required this.photo,
    required this.onActions,
  });

  final WorkerWork work;
  final Stage stage;
  final String title;
  final String? photo;
  final VoidCallback? onActions;

  /// Sana; yozuv shu kuni kiritilgan bo'lsa soati ham.
  String get _when {
    final at = work.createdAt?.toLocal();
    final day = parseApiDate(work.work.date);
    final date = day == null ? work.work.date : formatDate(day);
    return at != null && apiDate(at) == work.work.date
        ? formatDateTime(at)
        : date;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final w = work.work;
    return _Card(
      child: InkWell(
        onLongPress: onActions,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Row(
            children: [
              ModelThumb(url: photo, size: 56),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleMedium),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: unbroken('${groupDigits(w.qty)} dona'),
                            style: TextStyle(color: context.inkOf(stage.color)),
                          ),
                          if (work.brak > 0)
                            TextSpan(
                              text: unbroken(
                                ' · ${groupDigits(work.brak)} brak',
                              ),
                              style: TextStyle(color: p.danger),
                            ),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: AppFont.titleLarge,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    if (w.kind == Stage.upakovka || work.next != null)
                      Text(
                        w.kind == Stage.upakovka
                            ? '→ Tayyor ombor'
                            : '→ ${work.next!.title}',
                        style: const TextStyle(fontSize: AppFont.body),
                      ),
                    Text(
                      unbroken(formatSum(w.amountUzs)),
                      style: const TextStyle(
                        fontSize: AppFont.body,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      [if (w.kind != stage) w.kind.title, _when].join(' · '),
                      style: TextStyle(fontSize: AppFont.label, color: p.muted),
                    ),
                  ],
                ),
              ),
              if (onActions != null)
                IconButton(
                  tooltip: "Tahrirlash yoki o'chirish",
                  icon: const Icon(CupertinoIcons.ellipsis),
                  onPressed: onActions,
                ),
            ],
          ),
        ),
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
