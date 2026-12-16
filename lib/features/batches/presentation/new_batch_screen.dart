import 'dart:typed_data';

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/kg.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/filial_field.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/photo_pick.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../raw_materials/domain/raw_material.dart';
import '../../workers/domain/worker.dart';
import '../data/batch_providers.dart';

class _LotRow {
  int? rawId;
  final kg = TextEditingController();
}

/// Yangi partiya: bir yoki bir nechta xomashyo loti va kg (TZ 6.7).
/// Kg qoldiqdan oshsa maydon qizil, "Saqlash" o'chiq.
class NewBatchScreen extends ConsumerStatefulWidget {
  const NewBatchScreen({super.key});

  @override
  ConsumerState<NewBatchScreen> createState() => _NewBatchScreenState();
}

class _NewBatchScreenState extends ConsumerState<NewBatchScreen>
    with SaveFormMixin {
  final _rows = [_LotRow()];
  final _note = TextEditingController();
  int? _filialPick;
  int? _workerId;
  Uint8List? _photo;

  Future<void> _pick(ImageSource source) async {
    final out = await pickPhoto(source);
    if (out != null && mounted) setState(() => _photo = out);
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.kg.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  String? _overLimit(_LotRow r, List<RawMaterial> lots, AppL10n l) {
    final lot = lots.where((e) => e.id == r.rawId).firstOrNull;
    final kg = parseDecimal(r.kg.text);
    if (lot == null || kg == null) return null;
    // Bir lot bir necha qatorda bo'lsa, jami tekshiriladi.
    var total = Decimal.zero;
    for (final x in _rows) {
      if (x.rawId == r.rawId) total += parseDecimal(x.kg.text) ?? Decimal.zero;
    }
    if (total > Decimal.parse(lot.remainingKg)) {
      return l.batchKgLeft(formatKg(lot.remainingKg));
    }
    if (kg <= Decimal.zero) return l.commonRequired;
    return null;
  }

  Future<void> _save(int filialId, int? workerId) async {
    final repo = ref.read(batchesRepositoryProvider);
    int? id;
    final ok = await runSave((key) async {
      final b = await repo.create({
        'filial_id': filialId,
        'worker_id': ?workerId,
        'materials': [
          for (final r in _rows)
            {
              'raw_material_id': r.rawId,
              'kg': parseDecimal(r.kg.text).toString(),
            },
        ],
        'note': _note.text.trim().isEmpty ? null : _note.text.trim(),
      }, key);
      id = b.id;
    }, codeToField: const {'INSUFFICIENT_STOCK': 'kg'});
    if (!ok || !mounted) return;
    // Bichuv ochildi; rasm yuklanmasa ham bichuv qoladi, xabar chiqadi.
    if (_photo != null && id != null) {
      try {
        await repo.uploadPhoto(id!, _photo!);
      } catch (e) {
        if (mounted) showFailure(context, e);
      }
    }
    if (mounted) Navigator.of(context).pop(id);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final filialId = ref.watch(createFilialProvider) ?? _filialPick;
    final lotsValue = filialId == null
        ? const AsyncData(<RawMaterial>[])
        : ref.watch(rawInStockProvider(filialId));
    final lots = lotsValue.value ?? const <RawMaterial>[];
    final cutters = filialId == null
        ? const <Worker>[]
        : ref.watch(stageWorkersProvider((filialId, Stage.bichuv))).value ??
              const <Worker>[];
    // Bitta bichuvchi bo'lsa, o'zi tanlanadi.
    final workerId =
        _workerId ?? (cutters.length == 1 ? cutters.first.id : null);
    final errors = [for (final r in _rows) _overLimit(r, lots, l)];
    final blocked = errors.any((e) => e != null && e != l.commonRequired);
    return FormPage(
      title: l.batchNew,
      formKey: formKey,
      saving: saving,
      onSave: blocked || filialId == null
          ? null
          : () => _save(filialId, workerId),
      children: [
        FilialFormField(
          value: _filialPick,
          onChanged: (v) => setState(() {
            _filialPick = v;
            _workerId = null;
            for (final r in _rows) {
              r.rawId = null;
            }
          }),
        ),
        if (cutters.isNotEmpty)
          AppDropdown<int>(
            label: 'Bichuvchi',
            required: true,
            value: workerId,
            items: [for (final w in cutters) w.id],
            itemLabel: (id) => cutters.firstWhere((w) => w.id == id).fullName,
            serverError: err('worker_id'),
            onChanged: (v) => setState(() => _workerId = v),
          ),
        if (lotsValue.isLoading && !lotsValue.hasValue)
          const Padding(padding: EdgeInsets.all(24), child: LoadingState()),
        if (lotsValue.hasError)
          ErrorState(
            error: lotsValue.error!,
            onRetry: () => ref.invalidate(rawInStockProvider(filialId!)),
          ),
        if (filialId != null && lotsValue.hasValue && lots.isEmpty)
          EmptyState(text: l.batchNoRaw),
        for (var i = 0; i < _rows.length; i++) ...[
          Row(
            children: [
              Expanded(
                child: Text(
                  l.batchLotN(i + 1),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              if (_rows.length > 1)
                IconButton(
                  tooltip: l.commonDelete,
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _rows.removeAt(i)),
                ),
            ],
          ),
          const SizedBox(height: 6),
          AppDropdown<int>(
            label: l.batchLot,
            required: true,
            value: _rows[i].rawId,
            items: [for (final r in lots) r.id],
            itemLabel: (id) {
              final r = lots.firstWhere((e) => e.id == id);
              return '${r.name}${r.color == null ? '' : ', ${r.color}'} — '
                  '${l.batchLeft(formatKg(r.remainingKg))}';
            },
            onChanged: (v) => setState(() => _rows[i].rawId = v),
          ),
          AppTextField(
            controller: _rows[i].kg,
            label: l.batchKg,
            required: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [decimalInput],
            errorText: errors[i] == l.commonRequired ? null : errors[i],
            serverError: err('kg') ?? err('materials'),
            onChanged: (_) => setState(() {}),
            validator: (v) {
              final d = parseDecimal(v ?? '');
              return d == null || d <= Decimal.zero ? l.commonRequired : null;
            },
          ),
        ],
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            icon: const Icon(Icons.add),
            label: Text(l.batchAddLot),
            onPressed: () => setState(() => _rows.add(_LotRow())),
          ),
        ),
        const SizedBox(height: 8),
        _PhotoRow(
          photo: _photo,
          onPick: _pick,
          onClear: () => setState(() => _photo = null),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: _note,
          label: l.commonNote,
          maxLines: 3,
          serverError: err('note'),
        ),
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
                ? Icon(Icons.photo_outlined, color: scheme.outline)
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
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Kamera'),
                onPressed: () => onPick(ImageSource.camera),
              ),
              OutlinedButton.icon(
                icon: const Icon(Icons.photo_library_outlined),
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
