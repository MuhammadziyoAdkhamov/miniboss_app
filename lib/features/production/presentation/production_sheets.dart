import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/save_button.dart';
import '../../../theme/stage_style.dart';
import '../../batches/data/batch_providers.dart';
import '../../models/domain/garment_model.dart';
import '../data/production_repository.dart';
import '../domain/production.dart';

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

/// "Boshladi": hodimga berilgan ishni jarayonga o'tkazish.
Future<bool> showStartSheet(
  BuildContext context, {
  required Stage stage,
  required WorkerRow worker,
  int? modelId,
}) => _sheet(
  context,
  _ProdSheet(
    mode: _Mode.start,
    stage: stage,
    worker: worker,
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

enum _Mode { give, start, done }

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

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  String get _title => switch (widget.mode) {
    _Mode.give => 'Ish berish',
    _Mode.start => 'Ishni boshladi',
    _Mode.done => 'Bajarildi',
  };

  String get _button => switch (widget.mode) {
    _Mode.give => 'Berish',
    _Mode.start => 'Jarayonga o\'tkazish',
    _Mode.done => 'Bajarildi',
  };

  /// Tanlash mumkin bo'lgan modellar va ularning chegarasi.
  List<ModelQty> _options(List<ModelQty> waiting) => switch (widget.mode) {
    _Mode.give => waiting,
    _Mode.start => widget.worker?.givenByModel ?? const [],
    _Mode.done => widget.worker?.heldByModel ?? const [],
  };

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
      final o = opts.where((e) => e.modelId == id).firstOrNull;
      if (o != null && widget.mode != _Mode.give) _qty.text = '${o.qty}';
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
    final ok = await runSave(
      (key) => switch (widget.mode) {
        _Mode.give => repo.give(
          stage: widget.stage,
          workerId: workerId,
          modelId: modelId,
          qty: qty,
          date: _date,
          key: key,
        ),
        _Mode.start => repo.start(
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
      },
      codeToField: const {
        'STAGE_QTY_EXCEEDED': 'qty',
        'STAGE_DISABLED': 'next_stage',
      },
    );
    if (!ok || !mounted) return;
    showSnack(
      context,
      widget.mode == _Mode.done && widget.stage == Stage.upakovka
          ? 'Omborga tushdi: ${groupDigits(qty)} dona'
          : 'Saqlandi',
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stage = widget.stage;
    final waiting = widget.mode == _Mode.give
        ? ref.watch(stageWaitingProvider(stage))
        : null;
    final board = widget.mode == _Mode.give && widget.worker == null
        ? ref.watch(stageBoardProvider(stage))
        : null;
    final models = ref.watch(activeModelsProvider).value ?? const [];
    final opts = _options(waiting?.value ?? const []);
    if (_modelId == null && opts.length == 1) {
      _modelId = opts.first.modelId;
      if (widget.mode != _Mode.give) _qty.text = '${opts.first.qty}';
    }
    final chosen = opts.where((e) => e.modelId == _modelId).firstOrNull;
    final max = chosen?.qty;
    final qty = parseIntInput(_qty.text) ?? 0;
    final over = max != null && qty > max;
    final model = models.where((m) => m.id == _modelId).firstOrNull;
    final rate = model?.stageOf(stage)?.rateUzs ?? 0;
    final nextList = widget.mode == _Mode.done && stage != Stage.upakovka
        ? _nextStages(model)
        : const <Stage>[];
    if (!_nextTouched) _next = nextList.isEmpty ? null : nextList.first;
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
                AppDropdown<int>(
                  label: 'Model',
                  required: true,
                  value: _modelId,
                  items: [for (final o in opts) o.modelId],
                  itemLabel: (id) {
                    final o = opts.firstWhere((e) => e.modelId == id);
                    return '${o.label} — ${groupDigits(o.qty)} dona';
                  },
                  onChanged: (v) => _pickModel(v, opts),
                ),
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
                if (nextList.isNotEmpty) ...[
                  Text('Keyingi bo\'lim', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final s in nextList)
                        ChoiceChip(
                          avatar: Icon(
                            s.icon,
                            size: 20,
                            color: _next == s ? Colors.white : s.color,
                          ),
                          label: Text(s.title),
                          labelStyle: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            color: _next == s ? Colors.white : s.color,
                          ),
                          selectedColor: s.color,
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
                if (widget.mode == _Mode.done && stage == Stage.upakovka)
                  const _Note(
                    'Bajarilgan dona tayyor mahsulot omboriga tushadi.',
                  ),
                DateField(
                  label: 'Sana',
                  value: _date,
                  onChanged: (d) => setState(() => _date = d),
                  serverError: err('date'),
                ),
                if (rate > 0 && qty > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 16),
                    child: Text.rich(
                      TextSpan(
                        text:
                            '${groupDigits(qty)} × ${groupDigits(rate)} = '
                            '${formatSum(qty * rate)}',
                        style: theme.textTheme.titleMedium,
                        children: [
                          if (widget.mode != _Mode.done)
                            TextSpan(
                              text: '  bajarilganda hisoblanadi',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SaveButton(
            label: _button,
            onPressed: over || opts.isEmpty ? null : () => _save(_next),
            saving: saving,
          ),
        ],
      ),
    );
  }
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
                      '${t.modelName} · ${groupDigits(t.qty)} dona',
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
