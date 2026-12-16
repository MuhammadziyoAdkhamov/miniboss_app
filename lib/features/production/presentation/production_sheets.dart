import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/idempotency.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/ios_kit.dart' show ValueLine, unbroken;
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/save_button.dart';
import '../../../theme/stage_style.dart';
import '../../batches/data/batch_providers.dart';
import '../../models/domain/garment_model.dart';
import '../data/production_repository.dart';
import '../domain/production.dart';
import '../../../theme/app_colors.dart';

/// Pastdan chiquvchi oyna. Saqlansa `true`.
Future<bool> _sheet(BuildContext context, Widget child) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: child,
    ),
  );
  return ok ?? false;
}

/// "Ish berish": bo'limda kutayotgan ishdan hodimga.
Future<bool> showGiveSheet(
  BuildContext context, {
  required Stage stage,
  int? workerId,
  int? modelId,
}) => _sheet(
  context,
  _ProdSheet(
    mode: _Mode.give,
    stage: stage,
    workerId: workerId,
    modelId: modelId,
  ),
);

/// "Bajarildi": hodim tugatgan ish va keyingi bo'lim.
Future<bool> showFinishSheet(
  BuildContext context, {
  required Stage stage,
  required WorkerRow worker,
  int? modelId,
}) => _sheet(
  context,
  _ProdSheet(mode: _Mode.done, stage: stage, worker: worker, modelId: modelId),
);

/// "Ish qo'shish": bajarilgan ishni bitta oynada yozish. Hodim qo'lida yetmagan
/// dona bo'limda kutayotgan ishdan o'zi olinadi (berish + bajarildi).
Future<bool> showAddWorkSheet(
  BuildContext context, {
  required Stage stage,
  required WorkerRow worker,
  int? modelId,
}) => _sheet(
  context,
  _ProdSheet(mode: _Mode.add, stage: stage, worker: worker, modelId: modelId),
);

enum _Mode { give, done, add }

class _ProdSheet extends ConsumerStatefulWidget {
  const _ProdSheet({
    required this.mode,
    required this.stage,
    this.worker,
    this.workerId,
    this.modelId,
  });

  final _Mode mode;
  final Stage stage;
  final WorkerRow? worker;
  final int? workerId;
  final int? modelId;

  @override
  ConsumerState<_ProdSheet> createState() => _ProdSheetState();
}

class _ProdSheetState extends ConsumerState<_ProdSheet> with SaveFormMixin {
  final _qty = TextEditingController();
  DateTime _date = today();
  late int? _workerId = widget.worker?.workerId ?? widget.workerId;
  late int? _modelId = widget.modelId;
  Stage? _next;
  bool _nextTouched = false;

  /// Tanlangan qism; `null` — butun komplekt.
  /// Belgisi olingan qismlar; bo'sh bo'lsa to'liq komplekt.
  final _off = <String>{};
  bool _partsTouched = false;

  /// "Ish qo'shish"da sana va keyingi bo'lim yopiq turadi: ko'pincha kerakmas.
  bool _more = false;

  /// Shu oynada allaqachon berilgan dona (model bo'yicha): "bajarildi" o'tmay
  /// qolsa, qayta bosilganda ish ikkinchi marta berilmaydi.
  final _given = <int, int>{};
  String? _giveKey;
  (int, int, int, String)? _giveFor;

  bool get _finishes => widget.mode == _Mode.done || widget.mode == _Mode.add;

  int _held(int modelId) =>
      (widget.worker?.heldByModel ?? const <ModelQty>[])
          .where((m) => m.modelId == modelId)
          .fold(0, (a, m) => a + m.qty) +
      (_given[modelId] ?? 0);

  /// Yetmagan donani berib, keyin bajarildi deb yozadi.
  Future<void> _giveMissing(int workerId, int modelId, int qty) async {
    final missing = qty - _held(modelId);
    if (missing <= 0) return;
    // Javob kelmay qolsa, o'sha so'rov o'sha kalit bilan qaytadi.
    final what = (workerId, modelId, missing, apiDate(_date));
    if (_giveFor != what) {
      _giveFor = what;
      _giveKey = newIdempotencyKey();
    }
    await ref
        .read(productionRepositoryProvider)
        .give(
          stage: widget.stage,
          workerId: workerId,
          modelId: modelId,
          qty: missing,
          date: _date,
          key: _giveKey!,
        );
    _given[modelId] = (_given[modelId] ?? 0) + missing;
    _giveFor = null;
  }

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  String get _title => switch (widget.mode) {
    _Mode.give => 'Ish berish',
    _Mode.done => 'Bajarildi',
    _Mode.add => 'Ish qo\'shish',
  };

  String get _button => switch (widget.mode) {
    _Mode.give => 'Berish',
    _Mode.done => 'Bajarildi',
    _Mode.add => 'Saqlash',
  };

  /// Tanlash mumkin bo'lgan modellar va ularning chegarasi.
  List<ModelQty> _options(List<ModelQty> waiting) => switch (widget.mode) {
    _Mode.give => waiting,
    _Mode.done => widget.worker?.heldByModel ?? const [],
    _Mode.add => _merge(widget.worker?.heldByModel ?? const [], waiting),
  };

  /// Hodim qo'lidagi va bo'limda kutayotgan dona, model bo'yicha birga.
  static List<ModelQty> _merge(List<ModelQty> a, List<ModelQty> b) {
    final map = <int, ModelQty>{};
    for (final m in [...a, ...b]) {
      map[m.modelId] = ModelQty(
        modelId: m.modelId,
        modelName: m.modelName,
        color: m.color,
        qty: (map[m.modelId]?.qty ?? 0) + m.qty,
      );
    }
    return map.values.where((m) => m.qty > 0).toList();
  }

  /// Model narxlari bo'yicha keyingi yoqilgan bo'limlar.
  List<Stage> _nextStages(GarmentModel? m) {
    final after = Stage.values
        .where((s) => s.index > widget.stage.index)
        .toList();
    if (m == null || m.stages.isEmpty) return after;
    return after
        .where((s) => s.alwaysOn || (m.stageOf(s)?.enabled ?? true))
        .toList();
  }

  void _pickModel(int? id, List<ModelQty> opts) {
    setState(() {
      _modelId = id;
      _off.clear();
      _partsTouched = false;
      final o = opts.where((e) => e.modelId == id).firstOrNull;
      if (o != null && widget.mode != _Mode.give && widget.mode != _Mode.add) {
        _qty.text = '${o.qty}';
      }
      _nextTouched = false;
    });
  }

  Future<void> _save(Stage? next) async {
    final repo = ref.read(productionRepositoryProvider);
    final qty = parseIntInput(_qty.text) ?? 0;
    final workerId = _workerId;
    final modelId = _modelId;
    if (workerId == null || modelId == null) {
      formKey.currentState?.validate();
      return;
    }
    final names = [
      for (final p
          in ref
                  .read(activeModelsProvider)
                  .value
                  ?.where((m) => m.id == modelId)
                  .firstOrNull
                  ?.parts ??
              const <ModelPart>[])
        p.name,
    ];
    // Hamma qism belgilangan bo'lsa — oddiy to'liq komplekt.
    final picked = _finishes && names.length > 1 && names.any(_off.contains)
        ? names.where((p) => !_off.contains(p)).toList()
        : null;
    (int, int)? filled;
    final ok = await runSave(
      (key) => switch (widget.mode) {
        _Mode.done || _Mode.add when picked != null =>
          repo
              .donePart(
                stage: widget.stage,
                workerId: workerId,
                modelId: modelId,
                parts: picked,
                qty: qty,
                date: _date,
                next: next,
                key: key,
              )
              .then((r) => filled = r),
        _Mode.give => repo.give(
          stage: widget.stage,
          workerId: workerId,
          modelId: modelId,
          qty: qty,
          date: _date,
          key: key,
        ),
        _Mode.done => repo.done(
          stage: widget.stage,
          workerId: workerId,
          modelId: modelId,
          qty: qty,
          date: _date,
          next: next,
          key: key,
        ),
        _Mode.add => _giveMissing(workerId, modelId, qty).then(
          (_) => repo.done(
            stage: widget.stage,
            workerId: workerId,
            modelId: modelId,
            qty: qty,
            date: _date,
            next: next,
            key: key,
          ),
        ),
      },
      codeToField: const {
        'STAGE_QTY_EXCEEDED': 'qty',
        'STAGE_DISABLED': 'next_stage',
      },
    );
    if (!ok) {
      // Ish berilib, bajarildi o'tmagan bo'lsa, ro'yxat yangilansin.
      if (mounted && _given.isNotEmpty) refreshProduction(ref);
      return;
    }
    if (!mounted) return;
    showSnack(
      context,
      filled != null
          ? filled!.$1 > 0
                ? '${groupDigits(filled!.$1)} komplekt to\'ldi: ${formatSum(filled!.$2)}'
                : 'Saqlandi. Komplekt hali to\'lmadi'
          : _finishes && widget.stage == Stage.upakovka
          ? 'Omborga tushdi: ${groupDigits(qty)} dona'
          : 'Saqlandi',
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stage = widget.stage;
    final waiting = widget.mode == _Mode.give || widget.mode == _Mode.add
        ? ref.watch(stageWaitingProvider(stage))
        : null;
    final board = widget.mode == _Mode.give && widget.worker == null
        ? ref.watch(stageBoardProvider(stage))
        : null;
    final models = ref.watch(activeModelsProvider).value ?? const [];
    final opts = _options(waiting?.value ?? const []);
    if (_modelId == null && opts.length == 1) {
      _modelId = opts.first.modelId;
      if (widget.mode != _Mode.give && widget.mode != _Mode.add) {
        _qty.text = '${opts.first.qty}';
      }
    }
    final chosen = opts.where((e) => e.modelId == _modelId).firstOrNull;
    final qty = parseIntInput(_qty.text) ?? 0;
    final model = models.where((m) => m.id == _modelId).firstOrNull;
    final partNames = _finishes
        ? {for (final p in model?.parts ?? const <ModelPart>[]) p.name}
        : const <String>{};
    final worker = widget.worker;
    final partCard = partNames.length < 2 || worker == null
        ? null
        : ref
              .watch(workerPartsProvider((worker.workerId, stage)))
              .value
              ?.where((c) => c.modelId == _modelId)
              .firstOrNull;
    int left(String p) => partCard?.leftOf(p) ?? 0;
    // Chala komplekt bo'lsa, yetmayotgan qismlar o'zi belgilanadi.
    final missing = {
      for (final m in partCard?.missing ?? const <(String, int)>[]) m.$1,
    };
    if (!_partsTouched) {
      _off
        ..clear()
        ..addAll(
          missing.isEmpty
              ? const <String>[]
              : partNames.where((p) => !missing.contains(p)),
        );
    }
    final picked = partNames.where((p) => !_off.contains(p)).toList();
    final subset = partNames.length > 1 && picked.length < partNames.length;
    final max = chosen == null
        ? null
        : !subset
        // Chala komplektlar faqat yetmayotgan qism bilan to'ldiriladi.
        ? (chosen.qty - (_finishes ? partCard?.open ?? 0 : 0)).clamp(
            0,
            chosen.qty,
          )
        : picked
              .map((p) => (chosen.qty - left(p)).clamp(0, chosen.qty))
              .reduce((a, b) => a < b ? a : b);
    final over = max != null && qty > max;
    // Pul faqat to'lgan komplektga: qismlar ichidagi eng kam son.
    final sets = !subset
        ? qty
        : partNames
              .map((p) => left(p) + (picked.contains(p) ? qty : 0))
              .reduce((a, b) => a < b ? a : b);
    final rate = model?.stageOf(stage)?.rateUzs ?? 0;
    final nextList = _finishes && stage != Stage.upakovka
        ? _nextStages(model)
        : const <Stage>[];
    if (!_nextTouched) _next = nextList.isEmpty ? null : nextList.first;
    final adding = widget.mode == _Mode.add;
    final more =
        !adding || _more || err('next_stage') != null || err('date') != null;
    final workers = board?.value ?? const <WorkerRow>[];

    return Form(
      key: formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              children: [
                Row(
                  children: [
                    StageBadge(stage, size: 48),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _title,
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Text(
                            widget.worker == null
                                ? stage.title
                                : '${stage.title} · ${widget.worker!.fullName}',
                            style: theme.textTheme.bodyLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                if (widget.worker == null)
                  AppDropdown<int>(
                    label: 'Hodim',
                    required: true,
                    value: _workerId,
                    items: [for (final w in workers) w.workerId],
                    itemLabel: (id) =>
                        workers.firstWhere((w) => w.workerId == id).fullName,
                    onChanged: (v) => setState(() => _workerId = v),
                  ),
                if (waiting != null && waiting.hasValue && opts.isEmpty)
                  _Note(
                    '${stage.title}da kutayotgan ish yo\'q. Avval oldingi '
                    'bo\'limda "Bajarildi" kiriting.',
                    color: theme.colorScheme.error,
                  ),
                if (waiting != null && waiting.hasError && !waiting.hasValue)
                  ErrorState(
                    error: waiting.error!,
                    onRetry: () => ref.invalidate(stageWaitingProvider(stage)),
                  ),
                if (adding) ...[
                  for (final o in opts)
                    _ModelChoice(
                      model: o,
                      selected: o.modelId == _modelId,
                      onTap: () => _pickModel(o.modelId, opts),
                    ),
                  const SizedBox(height: 10),
                ] else
                  AppDropdown<int>(
                    label: 'Model',
                    required: true,
                    value: _modelId,
                    items: [for (final o in opts) o.modelId],
                    itemLabel: (id) {
                      final o = opts.firstWhere((e) => e.modelId == id);
                      return unbroken(
                        '${o.label} — ${groupDigits(o.qty)} dona',
                      );
                    },
                    onChanged: (v) => _pickModel(v, opts),
                  ),
                if (partNames.length > 1) ...[
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final p in partNames)
                        ChoiceChip(
                          label: Text(p),
                          labelStyle: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: _off.contains(p)
                                ? stage.color
                                : Colors.white,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 12,
                          ),
                          selected: !_off.contains(p),
                          // Kamida bittasi belgilangan qoladi.
                          onSelected: (on) => setState(() {
                            _partsTouched = true;
                            if (on) {
                              _off.remove(p);
                            } else if (picked.length > 1) {
                              _off.add(p);
                            }
                          }),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                ],
                BigQtyField(
                  controller: _qty,
                  label: 'Dona',
                  over: over,
                  onChanged: (_) => setState(() {}),
                  errorText: over
                      ? 'Ko\'pi bilan ${groupDigits(max)} dona'
                      : null,
                  serverError: err('qty'),
                ),
                if (!more)
                  _MoreRow(
                    text: [
                      dayHeading(_date),
                      if (_next != null) 'keyin ${_next!.title}',
                    ].join(', '),
                    onTap: () => setState(() => _more = true),
                  ),
                if (more && nextList.isNotEmpty) ...[
                  Text('Keyingi bo\'lim', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in nextList)
                        ChoiceChip(
                          avatar: Icon(
                            _next == s ? CupertinoIcons.check_mark : s.icon,
                            size: 20,
                            color: _next == s ? Colors.white : s.color,
                          ),
                          label: Text(s.title),
                          labelStyle: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: _next == s ? Colors.white : s.color,
                          ),
                          showCheckmark: false,
                          selected: _next == s,
                          onSelected: (_) => setState(() {
                            _next = s;
                            _nextTouched = true;
                          }),
                        ),
                    ],
                  ),
                  if (err('next_stage') != null)
                    _Note(err('next_stage')!, color: theme.colorScheme.error),
                  const SizedBox(height: 14),
                ],
                if (_finishes && stage == Stage.upakovka)
                  const _Note(
                    'Bajarilgan dona tayyor mahsulot omboriga tushadi.',
                  ),
                if (more)
                  DateField(
                    label: 'Sana',
                    value: _date,
                    onChanged: (d) => setState(() => _date = d),
                    serverError: err('date'),
                  ),
                if (rate > 0 && qty > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 16),
                    child: Column(
                      children: [
                        ValueLine(
                          !subset ? '1 dona narxi' : '1 komplekt narxi',
                          formatSum(rate),
                        ),
                        if (subset)
                          ValueLine(
                            "Komplekt to'ladi",
                            '${groupDigits(sets)} ta',
                          ),
                        ValueLine(
                          _finishes ? 'Ish haqi' : 'Bajarilsa',
                          formatSum(sets * rate),
                          strong: true,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          SaveButton(
            label: _button,
            onPressed: over || opts.isEmpty || (adding && qty <= 0)
                ? null
                : () => _save(_next),
            saving: saving,
          ),
        ],
      ),
    );
  }
}

/// "Ish qo'shish"da model qatori: nomi, rangi va mavjud dona. Bir bosishda.
class _ModelChoice extends StatelessWidget {
  const _ModelChoice({
    required this.model,
    required this.selected,
    required this.onTap,
  });

  final ModelQty model;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const color = kSelectedColor;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? color.withValues(alpha: 0.16)
            : scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: selected ? BorderSide(color: color, width: 2) : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(
                  selected
                      ? CupertinoIcons.checkmark_circle_fill
                      : CupertinoIcons.circle,
                  color: selected ? color : scheme.onSurfaceVariant,
                  size: 26,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    model.label,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  unbroken('${groupDigits(model.qty)} dona bor'),
                  style: TextStyle(
                    fontSize: 17,
                    color: scheme.onSurfaceVariant,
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

/// Sana va keyingi bo'lim bitta qatorda; bosilsa ochiladi.
class _MoreRow extends StatelessWidget {
  const _MoreRow({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      child: Row(
        children: [
          Expanded(child: Text(text, style: const TextStyle(fontSize: 18))),
          Text(
            "O'zgartirish",
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.text, {this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      text,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: color),
    ),
  );
}

/// Adashib berilgan ishni qaytarib olish. Biror yozuv qaytarilsa `true`.
Future<bool> showUndoSheet(
  BuildContext context, {
  required Stage stage,
  required WorkerRow worker,
}) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => _UndoSheet(stage: stage, worker: worker),
  );
  return ok ?? false;
}

class _UndoSheet extends ConsumerStatefulWidget {
  const _UndoSheet({required this.stage, required this.worker});

  final Stage stage;
  final WorkerRow worker;

  @override
  ConsumerState<_UndoSheet> createState() => _UndoSheetState();
}

class _UndoSheetState extends ConsumerState<_UndoSheet> {
  late Future<List<WorkTake>> _takes = _load();
  bool _busy = false;

  Future<List<WorkTake>> _load() => ref
      .read(productionRepositoryProvider)
      .undoable(
        stage: widget.stage,
        workerId: widget.worker.workerId,
        modelIds: {for (final m in widget.worker.heldByModel) m.modelId},
        filialId: ref.read(selectedFilialProvider),
      );

  Future<void> _undo(WorkTake t) async {
    if (_busy) return;
    final ok = await confirmAction(
      context,
      title: 'Qaytarib olinsinmi?',
      body:
          '${widget.worker.fullName}: ${t.modelName}, '
          '${groupDigits(t.qty)} dona.\n'
          '${t.started ? "Ish jarayondan chiqadi." : "Ish yana kutayotganlarga qaytadi."}',
      confirmLabel: 'Qaytarish',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    try {
      await ref.read(productionRepositoryProvider).deleteTake(t.id);
      if (!mounted) return;
      showSnack(context, 'Qaytarildi: ${groupDigits(t.qty)} dona');
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<List<WorkTake>>(
      future: _takes,
      builder: (context, snap) {
        final list = snap.data ?? const <WorkTake>[];
        return ListView(
          shrinkWrap: true,
          padding: EdgeInsets.fromLTRB(
            16,
            0,
            16,
            16 + MediaQuery.viewPaddingOf(context).bottom,
          ),
          children: [
            Text('Ishni qaytarib olish', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(widget.worker.fullName, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 12),
            if (snap.connectionState != ConnectionState.done)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (snap.hasError)
              ErrorState(
                error: snap.error!,
                onRetry: () => setState(() => _takes = _load()),
              )
            else if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Text(
                  "Qaytarib bo'ladigan yozuv yo'q: ishning bir qismi "
                  'bajarilgan.',
                  style: theme.textTheme.bodyLarge,
                ),
              )
            else
              for (final t in list)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    minTileHeight: 64,
                    title: Text(
                      unbroken('${t.modelName} · ${groupDigits(t.qty)} dona'),
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      '${t.started ? 'Jarayonda' : 'Berilgan'} · '
                      '${formatDate(parseApiDate(t.date) ?? today())}',
                    ),
                    trailing: Icon(
                      CupertinoIcons.arrow_uturn_left,
                      color: theme.colorScheme.error,
                    ),
                    onTap: _busy ? null : () => _undo(t),
                  ),
                ),
          ],
        );
      },
    );
  }
}
