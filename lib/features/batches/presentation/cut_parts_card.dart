/// Bichuv natijasi qism va rang bo'yicha (TZ 2-versiya, 4- va 7-band).
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/money.dart';
import '../../../core/shared/shared_docs.dart';
import '../../../core/widgets/color_picker.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/paged_list.dart';
import '../../models/domain/garment_model.dart';
import '../data/batch_providers.dart';
import '../domain/batch.dart';

/// Bitta yozuv: qism, rang, dona.
@immutable
class CutPiece {
  const CutPiece(this.part, this.color, this.qty);

  factory CutPiece.fromJson(Map<String, Object?> j) => CutPiece(
    '${j['part'] ?? ''}',
    '${j['color'] ?? ''}',
    (j['qty'] as num?)?.toInt() ?? 0,
  );

  final String part;
  final String color;
  final int qty;

  Map<String, Object?> toJson() => {'part': part, 'color': color, 'qty': qty};
}

final cutPiecesProvider = AsyncNotifierProvider.autoDispose
    .family<CutPiecesNotifier, List<CutPiece>, int>(CutPiecesNotifier.new);

class CutPiecesNotifier extends AsyncNotifier<List<CutPiece>> {
  CutPiecesNotifier(this.batchId);

  final int batchId;

  @override
  Future<List<CutPiece>> build() async {
    final docs = ref.read(sharedDocsProvider);
    final value = await docs.load(
      _doc,
      legacy: docs.legacyKey('demo_cut_parts_$batchId'),
    );
    return [
      for (final e in (value as List<Object?>? ?? const []))
        CutPiece.fromJson((e as Map).cast<String, Object?>()),
    ];
  }

  DocRef get _doc => docRef('cut_pieces', entityId: batchId);

  Future<void> _set(List<CutPiece> list) async {
    try {
      await ref.read(sharedDocsProvider).save(_doc, [
        for (final p in list) p.toJson(),
      ]);
      state = AsyncData(List.unmodifiable(list));
    } on Object {
      // Boshqa telefon o'zgartirgan bo'lishi mumkin: yangisi o'qiladi.
      ref.invalidateSelf();
      rethrow;
    }
  }

  Future<void> add(CutPiece p) => _set([...?state.value, p]);

  Future<void> removeAt(int i) => _set([...?state.value]..removeAt(i));
}

/// Partiya sahifasidagi "Model: … / Kofta Ko'k 30 ta + … / JAMI" bloki.
class CutPartsCard extends ConsumerWidget {
  const CutPartsCard({super.key, required this.batch, required this.readOnly});

  final BatchDetail batch;
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final pieces = ref.watch(cutPiecesProvider(batch.id)).value ?? const [];
    final models = ref.watch(activeModelsProvider).value ?? const [];
    final model = models.where((m) => m.id == batch.modelId).firstOrNull;
    final parts = <String>[
      for (final ModelPart p in model?.parts ?? const <ModelPart>[]) p.name,
    ];
    final byPart = <String, int>{};
    for (final p in pieces) {
      byPart[p.part] = (byPart[p.part] ?? 0) + p.qty;
    }
    final total = pieces.fold(0, (a, p) => a + p.qty);
    final muted = theme.colorScheme.onSurfaceVariant;

    Future<void> add() async {
      final p = await _askPiece(context, parts);
      if (p != null) {
        if (!context.mounted) return;
        await runAction(
          context,
          () => ref.read(cutPiecesProvider(batch.id).notifier).add(p),
        );
      }
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'MODEL: ${(batch.modelName ?? '—').toUpperCase()}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Bichuv: qism va rang bo\'yicha',
              style: theme.textTheme.bodyLarge?.copyWith(color: muted),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 14,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (var i = 0; i < pieces.length; i++) ...[
                  if (i > 0)
                    Padding(
                      padding: const EdgeInsets.only(top: 26),
                      child: Text(
                        '+',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                          color: muted,
                        ),
                      ),
                    ),
                  _PieceTile(
                    piece: pieces[i],
                    onLongPress: readOnly
                        ? null
                        : () async {
                            final p = pieces[i];
                            if (await confirmDelete(
                              context,
                              '${p.part}, ${p.color}, ${p.qty} ta',
                            )) {
                              if (!context.mounted) return;
                              await runAction(
                                context,
                                () => ref
                                    .read(cutPiecesProvider(batch.id).notifier)
                                    .removeAt(i),
                              );
                            }
                          },
                  ),
                ],
                if (!readOnly)
                  Padding(
                    padding: const EdgeInsets.only(top: 26),
                    child: Material(
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: add,
                        child: SizedBox(
                          width: 96,
                          height: 96,
                          child: Icon(
                            CupertinoIcons.add,
                            size: 40,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            if (pieces.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Divider(height: 1),
              const SizedBox(height: 10),
              for (final e in byPart.entries)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          e.key,
                          style: TextStyle(fontSize: 20, color: muted),
                        ),
                      ),
                      Text(
                        '${groupDigits(e.value)} ta',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              Text(
                'JAMI: ${groupDigits(total)} ta',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PieceTile extends StatelessWidget {
  const _PieceTile({required this.piece, this.onLongPress});

  final CutPiece piece;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = colorFor(piece.color);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 110,
          child: Text(
            piece.part,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 6),
        GestureDetector(
          onLongPress: onLongPress == null
              ? null
              : () {
                  HapticFeedback.mediumImpact();
                  onLongPress!();
                },
          child: Container(
            width: 110,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  color: c,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    piece.color,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: onColorFor(c),
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: FittedBox(
                    child: Text(
                      '${groupDigits(piece.qty)} ta',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Yangi yozuv oynasi: qism, rang, dona.
Future<CutPiece?> _askPiece(BuildContext context, List<String> parts) =>
    showModalBottomSheet<CutPiece>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      useRootNavigator: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: _PieceSheet(parts: parts),
      ),
    );

class _PieceSheet extends StatefulWidget {
  const _PieceSheet({required this.parts});

  final List<String> parts;

  @override
  State<_PieceSheet> createState() => _PieceSheetState();
}

class _PieceSheetState extends State<_PieceSheet> {
  late String? _part = widget.parts.isEmpty ? null : widget.parts.first;
  final _partText = TextEditingController();
  final _colorText = TextEditingController();
  final _qty = TextEditingController();

  @override
  void dispose() {
    _partText.dispose();
    _colorText.dispose();
    _qty.dispose();
    super.dispose();
  }

  String get _partValue => (_partText.text.trim().isNotEmpty
      ? _partText.text.trim()
      : (_part ?? ''));

  String get _colorValue => _colorText.text.trim();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final qty = parseIntInput(_qty.text) ?? 0;
    final ready = _partValue.isNotEmpty && _colorValue.isNotEmpty && qty > 0;
    // Modelda qism bo'lsa — faqat ular; bo'lmasa odatiy nomlar. Katta-kichik
    // harf farqi bilan takrorlanmaydi.
    final seen = <String>{};
    final partChoices = [
      for (final p
          in widget.parts.isEmpty
              ? const ['Kofta', 'Ishton', 'Butun']
              : widget.parts)
        if (seen.add(p.trim().toLowerCase())) p.trim(),
    ];
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        const Text(
          'Bichildi',
          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        Text('Qism', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in partChoices)
              ChoiceChip(
                label: Text(p, style: const TextStyle(fontSize: 17)),
                selected: _part == p && _partText.text.trim().isEmpty,
                onSelected: (_) => setState(() {
                  _part = p;
                  _partText.clear();
                }),
              ),
          ],
        ),
        const SizedBox(height: 8),
        AppTextField(
          controller: _partText,
          label: 'Boshqa qism',
          onChanged: (_) => setState(() {}),
        ),
        ColorPickerField(
          controller: _colorText,
          onChanged: (_) => setState(() {}),
        ),
        BigQtyField(
          controller: _qty,
          label: 'Dona',
          onChanged: (_) => setState(() {}),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
            textStyle: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          onPressed: ready
              ? () =>
                    Navigator.of(context)
                        .pop(CutPiece(_partValue, _colorValue, qty))
              : null,
          child: const Text("Qo'shish"),
        ),
      ],
    );
  }
}
