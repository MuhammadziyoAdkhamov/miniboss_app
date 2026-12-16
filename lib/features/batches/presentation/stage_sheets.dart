import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/save_button.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/stage_style.dart';
import '../../models/domain/garment_model.dart';
import '../../workers/domain/worker.dart';
import '../data/batch_providers.dart';
import '../domain/batch.dart';

Future<bool> _sheet(BuildContext context, Widget child) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: child,
    ),
  );
  return ok ?? false;
}

/// "Bajarildi" oynasi.
Future<bool> showDoneSheet(
  BuildContext context, {
  required BatchDetail batch,
  required Stage stage,
}) => _sheet(context, _DoneSheet(batch: batch, stage: stage));

/// "Brak" oynasi.
Future<bool> showDefectSheet(
  BuildContext context, {
  required BatchDetail batch,
  required Stage stage,
}) => _sheet(context, _DefectSheet(batch: batch, stage: stage));

/// Yozuvni tahrirlash: dona va sana.
Future<bool> showEditWorkSheet(
  BuildContext context, {
  required StageWork work,
}) => _sheet(context, _EditWorkSheet(work: work));

class _Header extends StatelessWidget {
  const _Header({required this.stage, required this.title, this.subtitle});

  final Stage stage;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      children: [
        StageBadge(stage, size: 44),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (subtitle != null)
                Text(subtitle!, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Entry {
  int? workerId;
  final qty = TextEditingController();
}

class _DoneSheet extends ConsumerStatefulWidget {
  const _DoneSheet({required this.batch, required this.stage});

  final BatchDetail batch;
  final Stage stage;

  @override
  ConsumerState<_DoneSheet> createState() => _DoneSheetState();
}

class _DoneSheetState extends ConsumerState<_DoneSheet> with SaveFormMixin {
  final _entries = [_Entry()];
  DateTime _date = today();
  int? _modelId;

  bool get _isCut => widget.stage == Stage.bichuv;

  int? get _waiting =>
      _isCut ? null : widget.batch.stateOf(widget.stage)?.waiting;

  @override
  void initState() {
    super.initState();
    _modelId = widget.batch.modelId;
    final w = _waiting;
    if (w != null && w > 0) _entries.first.qty.text = '$w';
  }

  @override
  void dispose() {
    for (final e in _entries) {
      e.qty.dispose();
    }
    super.dispose();
  }

  int get _total =>
      _entries.fold(0, (a, e) => a + (parseIntInput(e.qty.text) ?? 0));

  int _rate(GarmentModel? m) {
    if (m == null) return 0;
    final st = m.stageOf(widget.stage);
    return st?.rateUzs ?? 0;
  }

  Future<void> _save() async {
    final l = AppL10n.of(context);
    final repo = ref.read(batchesRepositoryProvider);
    final total = _total;
    final ok = await runSave(
      (key) => repo.addWorks(widget.batch.id, {
        'stage': widget.stage.api,
        'date': apiDate(_date),
        if (_isCut && widget.batch.modelId == null) 'model_id': _modelId,
        'entries': [
          for (final e in _entries)
            {'worker_id': e.workerId, 'qty': parseIntInput(e.qty.text)},
        ],
      }, key),
      codeToField: const {
        'STAGE_QTY_EXCEEDED': 'qty',
        'MODEL_REQUIRED': 'model_id',
      },
    );
    if (!ok || !mounted) return;
    showSnack(
      context,
      widget.stage == Stage.upakovka
          ? l.stageToStock(groupDigits(total))
          : l.commonSaved,
    );
    Navigator.of(context).pop(true);
  }

  Widget _workerField(int i, List<Worker> list, Set<int?> chosen) =>
      AppDropdown<int>(
        label: AppL10n.of(context).workerLabel,
        required: true,
        value: _entries[i].workerId,
        items: [
          for (final w in list)
            if (w.id == _entries[i].workerId || !chosen.contains(w.id)) w.id,
        ],
        itemLabel: (id) => list.firstWhere((w) => w.id == id).fullName,
        onChanged: (v) => setState(() => _entries[i].workerId = v),
      );

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final b = widget.batch;
    final workers = ref.watch(stageWorkersProvider((b.filialId, widget.stage)));
    final models = ref.watch(activeModelsProvider).value ?? const [];
    final model = models.where((m) => m.id == _modelId).firstOrNull;
    final rate = _rate(model);
    final waiting = _waiting;
    final over = waiting != null && _total > waiting;
    final list = workers.value ?? const <Worker>[];
    final chosen = {for (final e in _entries) e.workerId};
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
                _Header(
                  stage: widget.stage,
                  title: '${widget.stage.title} — ${l.stageDoneButton}',
                  subtitle: waiting == null
                      ? null
                      : '${l.stageWaiting}: ${l.qtyPcs(groupDigits(waiting))}',
                ),
                if (_isCut && b.modelId == null)
                  AppDropdown<int>(
                    label: l.modelLabel,
                    required: true,
                    value: _modelId,
                    items: [for (final m in models) m.id],
                    itemLabel: (id) {
                      final m = models.firstWhere((e) => e.id == id);
                      return m.color == null ? m.name : '${m.name}, ${m.color}';
                    },
                    serverError: err('model_id'),
                    onChanged: (v) => setState(() => _modelId = v),
                  ),
                DateField(
                  label: l.commonDate,
                  value: _date,
                  onChanged: (d) => setState(() => _date = d),
                  serverError: err('date'),
                ),
                if (workers.hasValue && list.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      l.stageNoWorkers(widget.stage.position),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (_entries.length == 1) ...[
                  _workerField(0, list, chosen),
                  BigQtyField(
                    controller: _entries.first.qty,
                    label: l.qtyLabel,
                    over: over,
                    quickAdd: true,
                    onChanged: (_) => setState(() {}),
                    errorText: over ? l.stageMax(groupDigits(waiting)) : null,
                    serverError: err('qty'),
                  ),
                ] else
                  for (var i = 0; i < _entries.length; i++)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: _workerField(i, list, chosen)),
                        const SizedBox(width: 8),
                        Expanded(
                          flex: 2,
                          child: AppTextField(
                            controller: _entries[i].qty,
                            label: l.qtyLabel,
                            required: true,
                            keyboardType: TextInputType.number,
                            inputFormatters: [digitsOnly],
                            onChanged: (_) => setState(() {}),
                            errorText: over && i == _entries.length - 1
                                ? l.stageMax(groupDigits(waiting))
                                : null,
                            serverError: i == 0 ? err('qty') : null,
                            validator: (v) => (parseIntInput(v ?? '') ?? 0) <= 0
                                ? l.commonRequired
                                : null,
                          ),
                        ),
                        if (_entries.length > 1)
                          IconButton(
                            tooltip: l.commonDelete,
                            icon: Icon(
                              CupertinoIcons.minus_circle_fill,
                              color: Theme.of(context).colorScheme.error,
                            ),
                            onPressed: () => setState(
                              () => _entries.removeAt(i).qty.dispose(),
                            ),
                          ),
                      ],
                    ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    icon: const Icon(CupertinoIcons.person_badge_plus),
                    label: Text(l.stageAddWorker),
                    onPressed: () => setState(() => _entries.add(_Entry())),
                  ),
                ),
                if (rate > 0 && _total > 0)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      '${groupDigits(_total)} × ${groupDigits(rate)} = '
                      '${formatSum(_total * rate)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
              ],
            ),
          ),
          SaveButton(onPressed: over ? null : _save, saving: saving),
        ],
      ),
    );
  }
}

class _DefectSheet extends ConsumerStatefulWidget {
  const _DefectSheet({required this.batch, required this.stage});

  final BatchDetail batch;
  final Stage stage;

  @override
  ConsumerState<_DefectSheet> createState() => _DefectSheetState();
}

class _DefectSheetState extends ConsumerState<_DefectSheet> with SaveFormMixin {
  final _qty = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = today();
  // TZ v2 §4 (demo): false = Yaroqsiz, true = Tuzatishga.
  bool _toRepair = false;

  @override
  void dispose() {
    _qty.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppL10n.of(context);
    final ok = await runSave(
      (key) => ref.read(batchesRepositoryProvider).addDefect(widget.batch.id, {
        'stage': widget.stage.api,
        'qty': parseIntInput(_qty.text),
        // TODO(backend): TZ v2 §4 — alohida maydon (yaroqsiz/tuzatishga)
        // qo'shilguncha tanlov izohga prefiks sifatida yuboriladi.
        'note': _toRepair
            ? '[Tuzatishga] ${_note.text.trim()}'
            : _note.text.trim(),
        'date': apiDate(_date),
      }, key),
      codeToField: const {'STAGE_QTY_EXCEEDED': 'qty'},
    );
    if (!ok || !mounted) return;
    showSnack(context, l.commonSaved);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final waiting = widget.batch.stateOf(widget.stage)?.waiting ?? 0;
    final qty = parseIntInput(_qty.text) ?? 0;
    final over = qty > waiting;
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
                _Header(
                  stage: widget.stage,
                  title: '${widget.stage.title} — ${l.stageBrakButton}',
                  subtitle:
                      '${l.stageWaiting}: ${l.qtyPcs(groupDigits(waiting))}',
                ),
                BigQtyField(
                  controller: _qty,
                  label: l.qtyLabel,
                  over: over,
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  errorText: over ? l.stageMax(groupDigits(waiting)) : null,
                  serverError: err('qty'),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: CupertinoSlidingSegmentedControl<bool>(
                          groupValue: _toRepair,
                          onValueChanged: (v) =>
                              setState(() => _toRepair = v ?? false),
                          children: const {
                            false: Padding(
                              padding: EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                'Yaroqsiz',
                                style: TextStyle(fontSize: 15),
                              ),
                            ),
                            true: Padding(
                              padding: EdgeInsets.symmetric(vertical: 6),
                              child: Text(
                                'Tuzatishga',
                                style: TextStyle(fontSize: 15),
                              ),
                            ),
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Demo',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.orange,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                AppTextField(
                  controller: _note,
                  label: l.commonNote,
                  required: true,
                  maxLines: 2,
                  serverError: err('note'),
                ),
                DateField(
                  label: l.commonDate,
                  value: _date,
                  onChanged: (d) => setState(() => _date = d),
                  serverError: err('date'),
                ),
              ],
            ),
          ),
          SaveButton(onPressed: over ? null : _save, saving: saving),
        ],
      ),
    );
  }
}

class _EditWorkSheet extends ConsumerStatefulWidget {
  const _EditWorkSheet({required this.work});

  final StageWork work;

  @override
  ConsumerState<_EditWorkSheet> createState() => _EditWorkSheetState();
}

class _EditWorkSheetState extends ConsumerState<_EditWorkSheet>
    with SaveFormMixin {
  late final _qty = TextEditingController(text: '${widget.work.qty}');
  late DateTime _date = DateTime.parse(widget.work.date);

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = AppL10n.of(context);
    final ok = await runSave(
      (_) => ref.read(batchesRepositoryProvider).patchWork(widget.work.id, {
        'qty': parseIntInput(_qty.text),
        'date': apiDate(_date),
      }),
      codeToField: const {
        'STAGE_QTY_EXCEEDED': 'qty',
        'INSUFFICIENT_STOCK': 'qty',
      },
    );
    if (!ok || !mounted) return;
    showSnack(context, l.commonSaved);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final w = widget.work;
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
                _Header(
                  stage: w.kind,
                  title: w.workerName ?? w.kind.title,
                  subtitle: w.kind.title,
                ),
                BigQtyField(
                  controller: _qty,
                  label: l.qtyLabel,
                  serverError: err('qty'),
                ),
                DateField(
                  label: l.commonDate,
                  value: _date,
                  onChanged: (d) => setState(() => _date = d),
                ),
              ],
            ),
          ),
          SaveButton(onPressed: _save, saving: saving),
        ],
      ),
    );
  }
}
