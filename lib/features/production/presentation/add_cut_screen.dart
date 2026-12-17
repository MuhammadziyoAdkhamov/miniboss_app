import 'dart:typed_data';

import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/photo_pick.dart';
import '../../../data/repositories.dart';
import '../../batches/data/batch_providers.dart';
import '../../raw_materials/domain/raw_material.dart';
import '../data/production_repository.dart';
import '../domain/production.dart';
import 'work_sheets.dart';

/// Bichuvchiga yangi ish: model va bir yoki bir nechta rang (har rangning
/// matosi, kilosi, donasi alohida). Saqlansa `true`.
Future<bool> showAddCutScreen(
  BuildContext context, {
  required WorkerRow worker,
}) async =>
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => _AddCutScreen(worker: worker)),
    ) ??
    false;

class _LotRow {
  int? rawId;
  final kg = TextEditingController();
}

/// Bitta rang: o'z matosi va donasi. Serverda alohida ish bo'ladi.
class _Cut {
  final rows = [_LotRow()];
  final qty = TextEditingController();

  void dispose() {
    for (final r in rows) {
      r.kg.dispose();
    }
    qty.dispose();
  }
}

class _AddCutScreen extends ConsumerStatefulWidget {
  const _AddCutScreen({required this.worker});

  final WorkerRow worker;

  @override
  ConsumerState<_AddCutScreen> createState() => _AddCutScreenState();
}

class _AddCutScreenState extends ConsumerState<_AddCutScreen>
    with SaveFormMixin {
  final _cuts = [_Cut()];
  DateTime _date = today();
  int? _modelId;
  bool _modelMissing = false;
  Uint8List? _photo;

  @override
  void dispose() {
    for (final c in _cuts) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(ImageSource source) async {
    final out = await pickPhoto(source);
    if (out != null && mounted) setState(() => _photo = out);
  }

  Iterable<_LotRow> get _rows => _cuts.expand((c) => c.rows);

  /// Bir lot bir necha qatorda bo'lsa, jami tekshiriladi.
  String? _over(_LotRow r, List<RawMaterial> lots) {
    final lot = lots.where((e) => e.id == r.rawId).firstOrNull;
    if (lot == null) return null;
    var total = Decimal.zero;
    for (final x in _rows) {
      if (x.rawId == r.rawId) total += parseDecimal(x.kg.text) ?? Decimal.zero;
    }
    return total > Decimal.parse(lot.remainingKg)
        ? 'Omborda ${formatKg(lot.remainingKg)} bor'
        : null;
  }

  Future<void> _save() async {
    setState(() => _modelMissing = _modelId == null);
    if (_modelId == null) {
      formKey.currentState?.validate();
      return;
    }
    var ids = const <int>[];
    final ok = await runSave((key) async {
      ids = await ref.read(productionRepositoryProvider).addCuts({
        'filial_id': widget.worker.filialId,
        'worker_id': widget.worker.workerId,
        'model_id': _modelId,
        'date': apiDate(_date),
        'items': [
          for (final c in _cuts)
            {
              'plan_qty': parseIntInput(c.qty.text),
              'materials': [
                for (final r in c.rows)
                  {
                    'raw_material_id': r.rawId,
                    'kg': parseDecimal(r.kg.text).toString(),
                  },
              ],
            },
        ],
      }, key);
    }, codeToField: const {'INSUFFICIENT_STOCK': 'kg'});
    if (!ok || !mounted) return;
    // Ish ochildi; rasm yuklanmasa ham ish qoladi, xabar chiqadi.
    if (_photo != null) {
      try {
        for (final id in ids) {
          await ref.read(batchesRepositoryProvider).uploadPhoto(id, _photo!);
        }
      } catch (e) {
        if (mounted) showFailure(context, e);
      }
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  /// Maydon ekrandan ketgach yopiladi.
  void _later(VoidCallback dispose) =>
      WidgetsBinding.instance.addPostFrameCallback((_) => dispose());

  List<Widget> _cut(int i, List<RawMaterial> lots) {
    final cut = _cuts[i];
    final color = lots
        .where((e) => e.id == cut.rows.first.rawId)
        .map((e) => e.color)
        .firstOrNull;
    return [
      if (_cuts.length > 1)
        Row(
          children: [
            Expanded(
              child: Text(
                ['${i + 1}-rang', ?color].join(': '),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              tooltip: 'Rangni olib tashlash',
              icon: const Icon(CupertinoIcons.trash),
              onPressed: () => setState(() {
                _cuts.removeAt(i);
                _later(cut.dispose);
              }),
            ),
          ],
        ),
      for (final (n, row) in cut.rows.indexed) ...[
        Row(
          key: ObjectKey(row),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AppDropdown<int>(
                label: cut.rows.length == 1 ? 'Mato' : '${n + 1}-mato',
                required: true,
                value: row.rawId,
                items: [for (final r in lots) r.id],
                itemLabel: (id) {
                  final r = lots.firstWhere((e) => e.id == id);
                  return '${r.name}${r.color == null ? '' : ', ${r.color}'} '
                      '(${formatKg(r.remainingKg)} bor)';
                },
                onChanged: (v) => setState(() => row.rawId = v),
              ),
            ),
            if (cut.rows.length > 1)
              IconButton(
                tooltip: 'Olib tashlash',
                icon: const Icon(CupertinoIcons.xmark),
                onPressed: () => setState(() {
                  cut.rows.remove(row);
                  _later(row.kg.dispose);
                }),
              ),
          ],
        ),
        AppTextField(
          key: ObjectKey(row.kg),
          controller: row.kg,
          label: 'Kg',
          required: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [decimalInput],
          errorText: _over(row, lots),
          serverError: err('kg') ?? err('materials'),
          onChanged: (_) => setState(() {}),
          validator: (v) {
            final d = parseDecimal(v ?? '');
            return d == null || d <= Decimal.zero ? 'Kg ni kiriting' : null;
          },
        ),
      ],
      Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          icon: const Icon(CupertinoIcons.add),
          label: const Text("Yana mato qo'shish"),
          onPressed: () => setState(() => cut.rows.add(_LotRow())),
        ),
      ),
      const SizedBox(height: 16),
      BigQtyField(
        key: ObjectKey(cut),
        controller: cut.qty,
        label: 'Necha dona chiqadi',
        serverError: err('plan_qty'),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final filialId = widget.worker.filialId;
    final lotsValue = ref.watch(rawInStockProvider(filialId));
    final lots = lotsValue.value ?? const <RawMaterial>[];
    final blocked = _rows.any((r) => _over(r, lots) != null);
    return FormPage(
      title: "Model qo'shish",
      formKey: formKey,
      saving: saving,
      saveLabel: 'Jarayonga',
      dirty: _modelId != null || _photo != null,
      onSave: blocked || lots.isEmpty ? null : _save,
      children: [
        ModelField(
          value: _modelId,
          error: _modelMissing ? 'Modelni tanlang' : err('model_id'),
          onChanged: (v) => setState(() {
            _modelId = v;
            _modelMissing = false;
          }),
        ),
        if (lotsValue.isLoading && !lotsValue.hasValue)
          const Padding(padding: EdgeInsets.all(24), child: LoadingState()),
        if (lotsValue.hasError)
          ErrorState(
            error: lotsValue.error!,
            onRetry: () => ref.invalidate(rawInStockProvider(filialId)),
          ),
        if (lotsValue.hasValue && lots.isEmpty)
          WorkNote(
            "Omborda mato yo'q. Avval Ombor bo'limida mato kiriting.",
            color: Theme.of(context).colorScheme.error,
          ),
        for (var i = 0; i < _cuts.length; i++) ..._cut(i, lots),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          icon: const Icon(CupertinoIcons.add),
          label: const Text("Yana rang qo'shish"),
          onPressed: () => setState(() => _cuts.add(_Cut())),
        ),
        const SizedBox(height: 20),
        DateField(
          label: 'Sana',
          value: _date,
          onChanged: (d) => setState(() => _date = d),
          serverError: err('start_date') ?? err('date'),
        ),
        _PhotoRow(
          photo: _photo,
          onPick: _pick,
          onClear: () => setState(() => _photo = null),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

/// Bichuv rasmi: tanlangan rasm ko'rinishi, kamera va galereya tugmalari.
class _PhotoRow extends StatelessWidget {
  const _PhotoRow({
    required this.photo,
    required this.onPick,
    required this.onClear,
  });

  final Uint8List? photo;
  final ValueChanged<ImageSource> onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 88,
            height: 88,
            color: scheme.surfaceContainerHighest,
            child: photo == null
                ? Icon(CupertinoIcons.photo, color: scheme.outline)
                : Image.memory(photo!, fit: BoxFit.cover),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                icon: const Icon(CupertinoIcons.camera),
                label: const Text('Kamera'),
                onPressed: () => onPick(ImageSource.camera),
              ),
              OutlinedButton.icon(
                icon: const Icon(CupertinoIcons.photo_on_rectangle),
                label: const Text('Galereya'),
                onPressed: () => onPick(ImageSource.gallery),
              ),
              if (photo != null)
                TextButton(
                  onPressed: onClear,
                  child: const Text('Olib tashlash'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
