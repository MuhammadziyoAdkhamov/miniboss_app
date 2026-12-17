import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/idempotency.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/color_picker.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/ios_kit.dart' show ValueLine, unbroken;
import '../../../core/widgets/save_button.dart';
import '../../../data/repositories.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart';
import '../../batches/data/batch_providers.dart';
import '../../models/domain/garment_model.dart';
import '../../models/presentation/models_screen.dart' show ModelThumb;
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

/// Bichuvdan boshqa bo'limlar: kutayotgan ishdan hodimning jarayoniga.
Future<bool> showStartSheet(
  BuildContext context, {
  required Stage stage,
  required WorkerRow worker,
}) => _sheet(context, _StartSheet(stage: stage, worker: worker));

/// "Sanash": jarayondagi ishdan bajarilgani va braki.
Future<bool> showCountSheet(
  BuildContext context, {
  required Stage stage,
  required WorkerRow worker,
  required ModelQty model,
}) => _sheet(context, _CountSheet(stage: stage, worker: worker, held: model));

/// Bir nechta modelni bittada "Sanab oldim": har biri qo'ldagi to'liq soni
/// bilan, braksiz, bugungi sana. Har model uchun alohida so'rov ketadi.
Future<bool> showBulkCountSheet(
  BuildContext context, {
  required Stage stage,
  required WorkerRow worker,
}) => _sheet(context, _BulkCountSheet(stage: stage, worker: worker));

/// Bichuvda "Sanash".
Future<bool> showCountCutSheet(
  BuildContext context, {
  required WorkerRow worker,
  required CutJob job,
}) =>
    _sheet(context, _CountSheet(stage: Stage.bichuv, worker: worker, job: job));

/// Ishni (yoki bir qismini) kutayotganlarga qaytarish.
Future<bool> showReturnSheet(
  BuildContext context, {
  required Stage stage,
  required WorkerRow worker,
  required ModelQty model,
}) => _sheet(
  context,
  _QtySheet(
    stage: stage,
    title: 'Ishni qaytarish',
    subtitle: '${worker.fullName} · ${model.label}',
    button: 'Qaytarish',
    initial: model.qty,
    max: model.qty,
    done: 'Ish kutayotganlarga qaytdi',
    onSave: (ref, qty, key) => ref
        .read(productionRepositoryProvider)
        .giveBack(
          stage: stage,
          workerId: worker.workerId,
          modelId: model.modelId,
          cloth: model.cloth,
          qty: qty,
          key: key,
        ),
  ),
);

/// Adashib yozilgan model yoki rang: ish hamma bo'limda birga tuzaladi.
Future<bool> showFixSheet(
  BuildContext context, {
  required Stage stage,
  required List<int> batchIds,
  required int? modelId,
  required String cloth,
}) => _sheet(
  context,
  _FixSheet(stage: stage, batchIds: batchIds, modelId: modelId, cloth: cloth),
);

/// Bichuvda kutilgan sonni tuzatish.
Future<bool> showPlanSheet(BuildContext context, {required CutJob job}) =>
    _sheet(
      context,
      _QtySheet(
        stage: Stage.bichuv,
        title: "Sonini o'zgartirish",
        subtitle: job.label ?? 'Model tanlanmagan',
        button: 'Saqlash',
        initial: job.planQty,
        done: 'Saqlandi',
        onSave: (ref, qty, _) => ref.read(batchesRepositoryProvider).patch(
          job.batchId,
          {'plan_qty': qty},
        ),
      ),
    );

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({
    required this.stage,
    required this.title,
    required this.subtitle,
  });

  final Stage stage;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Row(
      children: [
        StageBadge(stage, size: 48),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(subtitle, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Oyna ichidagi izoh qatori.
class WorkNote extends StatelessWidget {
  const WorkNote(this.text, {super.key, this.color});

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

/// Model qatori: rasm, nomi, dona. Tanlangani yashil va belgili.
class _ModelRow extends StatelessWidget {
  const _ModelRow({
    required this.label,
    required this.photo,
    this.detail,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String? photo;
  final String? detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected
            ? kSelectedColor.withValues(alpha: 0.16)
            : scheme.surfaceContainerHighest,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: selected
              ? const BorderSide(color: kSelectedColor, width: 2)
              : BorderSide.none,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              children: [
                ModelThumb(url: photo, size: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (detail != null)
                        Text(
                          unbroken(detail!),
                          style: TextStyle(
                            fontSize: 17,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(
                    CupertinoIcons.checkmark_circle_fill,
                    color: kSelectedColor,
                    size: 26,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String _label(GarmentModel m) =>
    (m.color ?? '').trim().isEmpty ? m.name : '${m.name}, ${m.color}';

/// Modelni rasmi bilan tanlash: bosilsa ro'yxat ochiladi.
class ModelField extends ConsumerWidget {
  const ModelField({
    super.key,
    required this.value,
    required this.onChanged,
    this.error,
  });

  final int? value;
  final ValueChanged<int> onChanged;
  final String? error;

  Future<void> _open(BuildContext context, List<GarmentModel> models) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final id = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        builder: (ctx, scroll) => ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            for (final m in models)
              _ModelRow(
                label: _label(m),
                photo: m.thumbUrl ?? m.photoUrl,
                selected: m.id == value,
                onTap: () => Navigator.pop(ctx, m.id),
              ),
          ],
        ),
      ),
    );
    if (id != null) onChanged(id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(activeModelsProvider);
    final models = list.value ?? const <GarmentModel>[];
    final m = models.where((m) => m.id == value).firstOrNull;
    final scheme = Theme.of(context).colorScheme;
    if (list.hasError && !list.hasValue) {
      return ErrorState(
        error: list.error!,
        onRetry: () => ref.invalidate(activeModelsProvider),
      );
    }
    if (list.hasValue && models.isEmpty) {
      return WorkNote(
        "Hali model yo'q. Avval Yana → Modellar bo'limida model qo'shing.",
        color: scheme.error,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: models.isEmpty ? null : () => _open(context, models),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'Model *',
            floatingLabelBehavior: FloatingLabelBehavior.always,
            errorText: error,
            errorMaxLines: 3,
          ),
          child: Row(
            children: [
              if (m != null) ...[
                ModelThumb(url: m.thumbUrl ?? m.photoUrl, size: 48),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  m == null ? 'Tanlang' : _label(m),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: m == null ? null : FontWeight.w700,
                    color: m == null ? scheme.onSurfaceVariant : null,
                  ),
                ),
              ),
              Icon(
                CupertinoIcons.chevron_down,
                size: 20,
                color: scheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Nomi chapda, soni o'ngda: bir oynada bir nechta son kiritish uchun.
class QtyRow extends StatelessWidget {
  const QtyRow({
    super.key,
    required this.label,
    required this.controller,
    required this.onChanged,
    this.detail,
    this.error,
  });

  final String label;
  final TextEditingController controller;
  final VoidCallback onChanged;
  final String? detail;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final note = error ?? detail;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (note != null)
                  Text(
                    unbroken(note),
                    style: TextStyle(
                      fontSize: 16,
                      color: error == null
                          ? scheme.onSurfaceVariant
                          : scheme.error,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 130,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              inputFormatters: [
                digitsOnly,
                LengthLimitingTextInputFormatter(6),
              ],
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: error == null ? null : scheme.error,
              ),
              decoration: const InputDecoration(
                hintText: '0',
                contentPadding: EdgeInsets.symmetric(vertical: 10),
              ),
              onTap: () => controller.selection = TextSelection(
                baseOffset: 0,
                extentOffset: controller.text.length,
              ),
              onChanged: (_) => onChanged(),
            ),
          ),
        ],
      ),
    );
  }
}

class _StartSheet extends ConsumerStatefulWidget {
  const _StartSheet({required this.stage, required this.worker});

  final Stage stage;
  final WorkerRow worker;

  @override
  ConsumerState<_StartSheet> createState() => _StartSheetState();
}

class _StartSheetState extends ConsumerState<_StartSheet> with SaveFormMixin {
  /// Tanlangan model va ranglar: har biri o'z soni bilan.
  final _picked = <String, TextEditingController>{};
  DateTime _date = today();
  bool _touched = false;

  @override
  void dispose() {
    for (final c in _picked.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _toggle(ModelQty m) {
    _touched = true;
    final old = _picked.remove(m.key);
    if (old == null) {
      _picked[m.key] = TextEditingController(text: '${m.qty}');
    } else {
      // Maydon ekrandan ketgach yopiladi.
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  int _qty(ModelQty m) => parseIntInput(_picked[m.key]?.text ?? '') ?? 0;

  Future<void> _save(List<ModelQty> chosen) async {
    final ok = await runSave(
      (key) => ref
          .read(productionRepositoryProvider)
          .start(
            stage: widget.stage,
            workerId: widget.worker.workerId,
            items: [for (final m in chosen) (m, _qty(m))],
            date: _date,
            key: key,
          ),
      codeToField: const {'STAGE_QTY_EXCEEDED': 'qty'},
    );
    if (!mounted) return;
    if (!ok) {
      // Orada boshqa odam olgan bo'lishi mumkin: ro'yxat yangilanadi.
      ref.invalidate(stageWaitingProvider(widget.stage));
      return;
    }
    showSnack(context, "Jarayonga qo'shildi");
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final value = ref.watch(stageWaitingProvider(widget.stage));
    final list = value.value ?? const <ModelQty>[];
    final models = ref.watch(activeModelsProvider).value ?? const [];
    if (!_touched && _picked.isEmpty && list.length == 1) _toggle(list.first);
    final chosen = list.where((m) => _picked.containsKey(m.key)).toList();
    final total = chosen.fold(0, (a, m) => a + _qty(m));
    final bad = chosen.any((m) => _qty(m) <= 0 || _qty(m) > m.qty);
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
                _SheetHeader(
                  stage: widget.stage,
                  title: "Model qo'shish",
                  subtitle: '${widget.stage.title} · ${widget.worker.fullName}',
                ),
                if (value.isLoading && !value.hasValue)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: LoadingState(),
                  ),
                if (value.hasError && !value.hasValue)
                  ErrorState(
                    error: value.error!,
                    onRetry: () =>
                        ref.invalidate(stageWaitingProvider(widget.stage)),
                  ),
                if (value.hasValue && list.isEmpty)
                  WorkNote(
                    "${widget.stage.title} bo'limiga hali ish kelmagan. "
                    "Avval oldingi bo'limda \"Sanash\" qilinadi.",
                  ),
                if (list.length > 1)
                  const WorkNote('Bir nechtasini birga tanlash mumkin.'),
                for (final m in list) ...[
                  _ModelRow(
                    label: m.label,
                    photo: models
                        .where((x) => x.id == m.modelId)
                        .map((x) => x.thumbUrl ?? x.photoUrl)
                        .firstOrNull,
                    detail: [
                      '${groupDigits(m.qty)} dona',
                      if (m.sources.isNotEmpty)
                        '${m.sources.map((s) => s.title).join(', ')}dan',
                    ].join(' · '),
                    selected: _picked.containsKey(m.key),
                    onTap: () => setState(() => _toggle(m)),
                  ),
                  if (_picked[m.key] case final c?)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 2, 0, 6),
                      child: QtyRow(
                        key: ValueKey(m.key),
                        label: 'Nechta olinadi',
                        controller: c,
                        error: _qty(m) > m.qty
                            ? "Ko'pi bilan ${groupDigits(m.qty)} dona"
                            : null,
                        onChanged: () => setState(() {}),
                      ),
                    ),
                ],
                if (err('qty') != null)
                  WorkNote(
                    err('qty')!,
                    color: Theme.of(context).colorScheme.error,
                  ),
                if (chosen.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  DateField(
                    label: 'Sana',
                    value: _date,
                    onChanged: (d) => setState(() => _date = d),
                    serverError: err('date'),
                  ),
                  if (chosen.length > 1)
                    ValueLine(
                      'Jami',
                      '${groupDigits(total)} dona',
                      strong: true,
                    ),
                ],
              ],
            ),
          ),
          SaveButton(
            label: 'Jarayonga',
            onPressed: chosen.isEmpty || bad ? null : () => _save(chosen),
            saving: saving,
          ),
        ],
      ),
    );
  }
}

class _CountSheet extends ConsumerStatefulWidget {
  const _CountSheet({
    required this.stage,
    required this.worker,
    this.held,
    this.job,
  });

  final Stage stage;
  final WorkerRow worker;

  /// Bichuvdan boshqa bo'limda: hodim qo'lidagi model.
  final ModelQty? held;

  /// Bichuvda: ishning o'zi.
  final CutJob? job;

  @override
  ConsumerState<_CountSheet> createState() => _CountSheetState();
}

class _CountSheetState extends ConsumerState<_CountSheet> with SaveFormMixin {
  late final int? _left = widget.held?.qty ?? widget.job?.left;
  late final String _cloth = widget.held?.cloth ?? widget.job?.cloth ?? '';

  /// Dona; qismli modelda komplekt soni.
  late final _qty = TextEditingController(
    text: (_left ?? 0) > 0 ? '$_left' : '',
  );
  final _brak = TextEditingController();
  final _note = TextEditingController();

  /// Qismlar, har biri o'z sonida.
  final _parts = <String, TextEditingController>{};

  /// Qismlar nimaga ko'ra to'ldirilgani; qo'lda yozilgach tegilmaydi.
  String? _filled;
  bool _partsTouched = false;

  DateTime _date = today();
  late int? _modelId = widget.held?.modelId ?? widget.job?.modelId;
  Stage? _next;
  bool _nextTouched = false;

  bool get _isCut => widget.job != null;

  @override
  void dispose() {
    _qty.dispose();
    _brak.dispose();
    _note.dispose();
    for (final c in _parts.values) {
      c.dispose();
    }
    super.dispose();
  }

  /// Model tartibidagi keyingi bo'limlar.
  List<Stage> _nextStages(GarmentModel? m) {
    final after = Stage.values
        .where((s) => s.index > widget.stage.index)
        .toList();
    if (m == null || m.stages.isEmpty) return after;
    return after
        .where((s) => s.alwaysOn || (m.stageOf(s)?.enabled ?? true))
        .toList();
  }

  int _part(String p) => parseIntInput(_parts[p]?.text ?? '') ?? 0;

  /// Komplekt soni yozilsa hamma qism shunga to'ladi; oldin ortgani hisobda.
  void _fillParts(Iterable<String> names, int sets, int Function(String) left) {
    for (final p in names) {
      final n = (sets - left(p)).clamp(0, 999999);
      (_parts[p] ??= TextEditingController()).text = n == 0 ? '' : '$n';
    }
  }

  Future<void> _save(Map<String, int>? parts) async {
    final qty = parseIntInput(_qty.text) ?? 0;
    final brak = parts == null ? parseIntInput(_brak.text) ?? 0 : 0;
    final note = brak > 0 ? _note.text.trim() : null;
    final worker = widget.worker.workerId;
    final repo = ref.read(productionRepositoryProvider);
    (int, int)? filled;
    final ok = await runSave(
      (key) async {
        final job = widget.job;
        if (parts != null) {
          filled = await repo.donePart(
            stage: widget.stage,
            workerId: worker,
            modelId: _modelId!,
            cloth: _cloth,
            batchId: job?.batchId,
            parts: parts,
            date: _date,
            next: _next,
            key: key,
          );
        } else if (job != null) {
          await ref.read(batchesRepositoryProvider).addWorks(job.batchId, {
            'stage': widget.stage.api,
            'date': apiDate(_date),
            if (job.modelId == null) 'model_id': _modelId,
            'next_stage': _next?.api,
            'entries': [
              {'worker_id': worker, 'qty': qty},
            ],
            'brak_qty': brak,
            'brak_note': ?note,
          }, key);
        } else {
          await repo.done(
            stage: widget.stage,
            workerId: worker,
            modelId: _modelId!,
            cloth: _cloth,
            qty: qty,
            brak: brak,
            brakNote: note,
            date: _date,
            next: _next,
            key: key,
          );
        }
      },
      codeToField: const {
        'STAGE_QTY_EXCEEDED': 'qty',
        'STAGE_DISABLED': 'next_stage',
      },
    );
    if (!ok || !mounted) return;
    final f = filled;
    showSnack(
      context,
      f != null
          ? f.$1 > 0
                ? "${groupDigits(f.$1)} komplekt to'ldi: ${formatSum(f.$2)}"
                : "Saqlandi. Komplekt hali to'lmadi"
          : widget.stage == Stage.upakovka
          ? 'Omborga tushdi: ${groupDigits(qty)} dona'
          : 'Saqlandi',
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stage = widget.stage;
    final models = ref.watch(activeModelsProvider).value ?? const [];
    final model = models.where((m) => m.id == _modelId).firstOrNull;
    final rate = model?.stageOf(stage)?.rateUzs ?? 0;

    // Qismlar (kostyum, ishton): bichuvda modeli tanlangan ishda.
    final names = _isCut && widget.job!.modelId == null
        ? const <String>[]
        : {for (final p in model?.parts ?? const <ModelPart>[]) p.name}
              .toList();
    final byPart = names.length > 1;
    final cards = byPart
        ? ref.watch(workerPartsProvider((widget.worker.workerId, stage)))
        : null;
    final card = cards?.value
        ?.where((c) => c.key == workKey(_modelId ?? 0, _cloth))
        .firstOrNull;
    int left(String p) => card?.leftOf(p) ?? 0;

    for (final p in names) {
      _parts[p] ??= TextEditingController();
    }
    // Boshida hamma qism to'liq komplektga to'ldirilgan turadi.
    final sign = '$_modelId|${[for (final p in names) '$p:${left(p)}']}';
    if (byPart && !_partsTouched && _filled != sign) {
      final first = _filled == null;
      _filled = sign;
      void fill() => _fillParts(names, parseIntInput(_qty.text) ?? 0, left);
      if (first) {
        fill();
      } else {
        // Maydonlar ekranda: yozish chizish tugagach.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && !_partsTouched) setState(fill);
        });
      }
    }

    final held = widget.held?.qty;
    // Komplekt: oldin ortgani bilan birga eng kam qism.
    final sets = byPart
        ? names.map((p) => left(p) + _part(p)).reduce((a, b) => a < b ? a : b)
        : parseIntInput(_qty.text) ?? 0;
    // Hamma qism teng va hech narsa ortmagan bo'lsa: oddiy to'liq komplekt.
    final even =
        !byPart || names.every((p) => left(p) == 0 && _part(p) == sets);
    final brak = even ? parseIntInput(_brak.text) ?? 0 : 0;
    String? partOver(String p) {
      if (held == null) return null;
      final can = (held - left(p)).clamp(0, held);
      return _part(p) > can ? "Ko'pi bilan ${groupDigits(can)} dona" : null;
    }

    final over = byPart
        ? names.any((p) => partOver(p) != null) ||
              (held != null && sets + brak > held)
        : held != null && sets + brak > held;
    final extra = [
      for (final p in names)
        if (left(p) + _part(p) > sets)
          '$p ${groupDigits(left(p) + _part(p) - sets)} ta',
    ];
    final written = byPart
        ? names.fold(0, (a, p) => a + _part(p))
        : parseIntInput(_qty.text) ?? 0;

    final nextList = stage == Stage.upakovka
        ? const <Stage>[]
        : _nextStages(model);
    // Modelda bo'limlar tartibi yozilmagan bo'lsa, o'zi tanlanmaydi.
    final ordered = model != null && model.stages.any((s) => s.enabled);
    if (!_nextTouched) _next = ordered ? nextList.firstOrNull : null;

    final total = _left;
    final rest = total == null ? null : total - sets - brak;
    final empty = _isCut ? written <= 0 : written + brak <= 0;
    final blocked =
        over ||
        empty ||
        _modelId == null ||
        (cards != null && cards.isLoading && !cards.hasValue) ||
        (nextList.isNotEmpty && _next == null);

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
                _SheetHeader(
                  stage: stage,
                  title: 'Sanash',
                  subtitle: [
                    widget.worker.fullName,
                    ?(widget.held?.label ??
                        widget.job?.label ??
                        (model == null ? null : _label(model))),
                  ].join(' · '),
                ),
                if (widget.job != null && widget.job!.modelId == null)
                  ModelField(
                    value: _modelId,
                    error: err('model_id'),
                    onChanged: (v) => setState(() {
                      _modelId = v;
                      _nextTouched = false;
                    }),
                  ),
                BigQtyField(
                  controller: _qty,
                  label: byPart ? 'Komplekt' : 'Bajarildi, dona',
                  allowZero: byPart || (!_isCut && brak > 0),
                  over: over,
                  onChanged: (_) => setState(() {
                    if (!byPart) return;
                    _partsTouched = true;
                    _fillParts(names, parseIntInput(_qty.text) ?? 0, left);
                  }),
                  errorText: held != null && sets + brak > held
                      ? "Brak bilan birga ko'pi ${groupDigits(held)} dona"
                      : null,
                  serverError: err('qty') ?? err('parts'),
                ),
                for (final p in byPart ? names : const <String>[])
                  QtyRow(
                    label: p,
                    controller: _parts[p]!,
                    detail: left(p) > 0
                        ? 'oldin ortgani ${groupDigits(left(p))} ta'
                        : null,
                    error: partOver(p),
                    onChanged: () => setState(() {
                      _partsTouched = true;
                      final n = names
                          .map((p) => left(p) + _part(p))
                          .reduce((a, b) => a < b ? a : b);
                      _qty.text = '$n';
                    }),
                  ),
                if (extra.isNotEmpty && !over)
                  WorkNote(
                    'Ortib turadi: ${extra.join(', ')}. '
                    'Keyingi komplektga qo\'shiladi.',
                  ),
                if (byPart) const SizedBox(height: 8),
                if (even)
                  AppTextField(
                    controller: _brak,
                    label: 'Brak, dona',
                    hint: '0',
                    keyboardType: TextInputType.number,
                    inputFormatters: [digitsOnly],
                    serverError: err('brak_qty'),
                    onChanged: (_) => setState(() {}),
                  ),
                if (brak > 0)
                  AppTextField(
                    controller: _note,
                    label: 'Brak sababi',
                    required: true,
                    serverError: err('brak_note'),
                    validator: (v) => (v ?? '').trim().isEmpty
                        ? 'Brak sababini yozing'
                        : null,
                  ),
                if (rest != null && rest > 0 && !empty)
                  WorkNote('Yana ${groupDigits(rest)} dona jarayonda qoladi'),
                if (_isCut && rest != null && rest < 0)
                  WorkNote("Kutilganidan ${groupDigits(-rest)} ta ko'p chiqdi"),
                if (nextList.isNotEmpty) ...[
                  Text("Keyingi bo'lim", style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  if (model != null && !ordered)
                    WorkNote(
                      "Bu modelda bo'limlar tartibi yozilmagan. "
                      "Keyingi bo'limni o'zingiz tanlang.",
                      color: theme.colorScheme.error,
                    ),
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
                            color: _next == s
                                ? Colors.white
                                : theme.colorScheme.onSurface,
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
                    WorkNote(
                      err('next_stage')!,
                      color: theme.colorScheme.error,
                    ),
                  const SizedBox(height: 20),
                ],
                if (stage == Stage.upakovka)
                  const WorkNote('Tayyor omborga tushadi.'),
                DateField(
                  label: 'Sana',
                  value: _date,
                  onChanged: (d) => setState(() => _date = d),
                  serverError: err('date'),
                ),
                if (model != null && rate == 0)
                  WorkNote(
                    'Bu modelda ${stage.title} narxi yozilmagan: ish haqi '
                    "0 bo'ladi. Narxni Modellar bo'limida yozing.",
                    color: theme.colorScheme.error,
                  ),
                if (rate > 0 && written > 0) ...[
                  ValueLine(
                    byPart ? '1 komplekt narxi' : '1 dona narxi',
                    formatSum(rate),
                  ),
                  ValueLine('Ish haqi', formatSum(sets * rate), strong: true),
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
          SaveButton(
            onPressed: blocked
                ? null
                : () => _save(
                    even
                        ? null
                        : {
                            for (final p in names)
                              if (_part(p) > 0) p: _part(p),
                          },
                  ),
            saving: saving,
          ),
        ],
      ),
    );
  }
}

class _FixSheet extends ConsumerStatefulWidget {
  const _FixSheet({
    required this.stage,
    required this.batchIds,
    required this.modelId,
    required this.cloth,
  });

  final Stage stage;
  final List<int> batchIds;
  final int? modelId;
  final String cloth;

  @override
  ConsumerState<_FixSheet> createState() => _FixSheetState();
}

class _FixSheetState extends ConsumerState<_FixSheet> with SaveFormMixin {
  late final _color = TextEditingController(text: widget.cloth);
  late int? _modelId = widget.modelId;

  @override
  void dispose() {
    _color.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final cloth = _color.text.trim();
    final ok = await runSave(
      (key) => ref
          .read(productionRepositoryProvider)
          .fix(
            widget.batchIds,
            modelId: _modelId == widget.modelId ? null : _modelId,
            cloth: cloth == widget.cloth ? null : cloth,
            key: key,
          ),
    );
    if (!ok || !mounted) return;
    showSnack(context, 'Tuzatildi');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final same =
        _modelId == widget.modelId && _color.text.trim() == widget.cloth;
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
                _SheetHeader(
                  stage: widget.stage,
                  title: 'Tuzatish',
                  subtitle: 'Model va rang',
                ),
                WorkNote(
                  "Shu ish hamma bo'limda birga o'zgaradi. Model o'zgarsa ish "
                  'haqi yangi model narxida qayta hisoblanadi.'
                  '${widget.batchIds.length > 1 ? ' ${widget.batchIds.length} ta bichuv tuzatiladi.' : ''}',
                ),
                ModelField(
                  value: _modelId,
                  error: err('model_id'),
                  onChanged: (v) => setState(() => _modelId = v),
                ),
                ColorPickerField(
                  controller: _color,
                  serverError: err('color'),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          SaveButton(onPressed: same ? null : _save, saving: saving),
        ],
      ),
    );
  }
}

/// Bitta son so'raydigan oyna.
class _QtySheet extends ConsumerStatefulWidget {
  const _QtySheet({
    required this.stage,
    required this.title,
    required this.subtitle,
    required this.button,
    required this.done,
    required this.onSave,
    this.initial,
    this.max,
  });

  final Stage stage;
  final String title;
  final String subtitle;
  final String button;

  /// Saqlangandan keyingi xabar.
  final String done;
  final int? initial;
  final int? max;
  final Future<void> Function(WidgetRef ref, int qty, String key) onSave;

  @override
  ConsumerState<_QtySheet> createState() => _QtySheetState();
}

class _QtySheetState extends ConsumerState<_QtySheet> with SaveFormMixin {
  late final _qty = TextEditingController(text: '${widget.initial ?? ''}');

  @override
  void dispose() {
    _qty.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final ok = await runSave(
      (key) => widget.onSave(ref, parseIntInput(_qty.text) ?? 0, key),
      codeToField: const {'STAGE_QTY_EXCEEDED': 'qty'},
    );
    if (!ok || !mounted) return;
    showSnack(context, widget.done);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final max = widget.max;
    final over = max != null && (parseIntInput(_qty.text) ?? 0) > max;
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
                _SheetHeader(
                  stage: widget.stage,
                  title: widget.title,
                  subtitle: widget.subtitle,
                ),
                BigQtyField(
                  controller: _qty,
                  label: 'Dona',
                  over: over,
                  onChanged: (_) => setState(() {}),
                  errorText: over
                      ? "Ko'pi bilan ${groupDigits(max)} dona"
                      : null,
                  serverError: err('qty') ?? err('plan_qty'),
                ),
              ],
            ),
          ),
          SaveButton(
            label: widget.button,
            onPressed: over ? null : _save,
            saving: saving,
          ),
        ],
      ),
    );
  }
}

class _BulkCountSheet extends ConsumerStatefulWidget {
  const _BulkCountSheet({required this.stage, required this.worker});

  final Stage stage;
  final WorkerRow worker;

  @override
  ConsumerState<_BulkCountSheet> createState() => _BulkCountSheetState();
}

class _BulkCountSheetState extends ConsumerState<_BulkCountSheet> {
  late final List<ModelQty> _held = widget.worker.heldByModel
      .where((m) => m.qty > 0)
      .toList();
  late final Set<String> _picked = {for (final m in _held) m.key};
  bool _saving = false;

  Future<void> _save() async {
    final repo = ref.read(productionRepositoryProvider);
    final chosen = _held.where((m) => _picked.contains(m.key)).toList();
    setState(() => _saving = true);
    var saved = 0;
    var pieces = 0;
    final failed = <String>[];
    Object? error;
    for (final m in chosen) {
      try {
        await repo.done(
          stage: widget.stage,
          workerId: widget.worker.workerId,
          modelId: m.modelId,
          cloth: m.cloth,
          qty: m.qty,
          date: today(),
          key: newIdempotencyKey(),
        );
        saved++;
        pieces += m.qty;
      } on Object catch (e) {
        failed.add(m.label);
        error ??= e;
      }
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (failed.isEmpty) {
      showSnack(
        context,
        'Sanab olindi: $saved ta model, ${groupDigits(pieces)} dona',
      );
    } else {
      showSnack(
        context,
        '${saved > 0 ? 'Saqlandi: $saved ta. ' : ''}'
        'Saqlanmadi: ${failed.join(', ')}. ${failureText(context, error!)}',
        duration: const Duration(seconds: 6),
      );
    }
    // Bittasi saqlangan bo'lsa ham ro'yxat yangilansin.
    Navigator.of(context).pop(saved > 0);
  }

  @override
  Widget build(BuildContext context) {
    final models = ref.watch(activeModelsProvider).value ?? const [];
    String? photo(int id) => models
        .where((m) => m.id == id)
        .map((m) => m.thumbUrl ?? m.photoUrl)
        .firstOrNull;
    final total = _held
        .where((m) => _picked.contains(m.key))
        .fold(0, (a, m) => a + m.qty);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SheetHeader(
            stage: widget.stage,
            title: 'Sanab oldim',
            subtitle: widget.worker.fullName,
          ),
          const WorkNote(
            "Belgilangan har bir model to'liq soni bilan bajarilgan bo'ladi, "
            'braksiz, bugungi sana bilan. Kami yoki braki bo\'lsa, o\'shani '
            'alohida "Sanash" bilan yozing.',
          ),
          for (final m in _held)
            _ModelRow(
              label: m.label,
              photo: photo(m.modelId),
              detail: '${groupDigits(m.qty)} dona',
              selected: _picked.contains(m.key),
              onTap: _saving
                  ? () {}
                  : () => setState(
                      () => _picked.contains(m.key)
                          ? _picked.remove(m.key)
                          : _picked.add(m.key),
                    ),
            ),
          const SizedBox(height: 8),
          SaveButton(
            label: _picked.isEmpty
                ? 'Model belgilang'
                : 'Sanab oldim: ${_picked.length} ta, ${groupDigits(total)} dona',
            onPressed: _picked.isEmpty ? null : _save,
            saving: _saving,
          ),
        ],
      ),
    );
  }
}
