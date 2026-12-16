import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/shared/shared_docs.dart';
import '../../../core/widgets/color_picker.dart';
import '../../../core/widgets/paged_list.dart';

/// Bitta rang qatori: nomi va soni.
class StockColorLine {
  const StockColorLine(this.name, this.qty);

  final String name;
  final int qty;

  Map<String, dynamic> toJson() => {'name': name, 'qty': qty};

  static StockColorLine? fromJson(Object? j) {
    if (j is! Map) return null;
    final name = j['name'];
    final qty = j['qty'];
    if (name is! String || qty is! num) return null;
    return StockColorLine(name, qty.toInt());
  }
}

/// Modelning bitta filial omboridagi ranglari.
final stockColorsProvider = FutureProvider.autoDispose
    .family<List<StockColorLine>, DocRef>((ref, doc) async {
      final data = await ref.read(sharedDocsProvider).load(doc);
      if (data is! List) return const [];
      return data
          .map(StockColorLine.fromJson)
          .whereType<StockColorLine>()
          .where((c) => c.qty > 0)
          .toList();
    });

/// Model qatori ochilganda ko'rinadigan rang bo'limi.
///
/// "Hammasi" tanlangan bo'lsa filiallar ranglari qo'shib ko'rsatiladi,
/// kiritish uchun bitta filial tanlanadi.
class StockColorsSection extends ConsumerWidget {
  const StockColorsSection({
    super.key,
    required this.modelId,
    required this.modelName,
    required this.qty,
    required this.filialIds,
    required this.readOnly,
    this.color,
  });

  final int modelId;
  final String modelName;

  /// Modelning o'z rangi (bo'lsa): ajratilmagan qoldiq shu nomda ko'rinadi.
  final String? color;
  final int qty;

  /// Shu son qaysi filial(lar) omboridan.
  final List<int> filialIds;
  final bool readOnly;

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    DocRef doc,
    List<StockColorLine> lines,
  ) async {
    final result = await showModalBottomSheet<List<StockColorLine>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ColorsSheet(
        modelName: modelName,
        maxQty: qty,
        initial: lines,
      ),
    );
    if (result == null || !context.mounted) return;
    await runAction(
      context,
      () => ref.read(sharedDocsProvider).save(doc, [
        for (final c in result) c.toJson(),
      ]),
    );
    ref.invalidate(stockColorsProvider(doc));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final docs = [
      for (final f in filialIds)
        docRef('stock_colors', entityId: modelId, filialId: f),
    ];
    final values = [for (final d in docs) ref.watch(stockColorsProvider(d))];
    final failed = values.any((v) => v.hasError);
    final byName = <String, int>{};
    for (final v in values) {
      for (final c in v.value ?? const <StockColorLine>[]) {
        byName[c.name] = (byName[c.name] ?? 0) + c.qty;
      }
    }
    final lines = values.any((v) => v.isLoading)
        ? null
        : [for (final e in byName.entries) StockColorLine(e.key, e.value)];
    final theme = Theme.of(context);
    if (lines == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final used = lines.fold<int>(0, (a, c) => a + c.qty);
    final rest = qty - used;
    final shown = [
      ...lines,
      if (rest > 0 || lines.isEmpty)
        StockColorLine(
          (color ?? '').trim().isEmpty
              ? 'Rangsiz'
              : color!.trim(),
          rest,
        ),
    ];
    return Container(
      width: double.infinity,
      color: theme.colorScheme.surfaceContainerLow,
      padding: const EdgeInsets.fromLTRB(72, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ranglar',
            style: theme.textTheme.titleSmall?.copyWith(fontSize: 15),
          ),
          const SizedBox(height: 4),
          for (final c in shown)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(
                    child: Text(c.name, style: const TextStyle(fontSize: 17)),
                  ),
                  Text(
                    '${c.qty}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          if (failed)
            const Text("Ranglar o'qilmadi", style: TextStyle(fontSize: 15)),
          if (!readOnly && !failed && docs.length == 1)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  textStyle: const TextStyle(fontSize: 15),
                ),
                onPressed: () => _edit(context, ref, docs.single, lines),
                icon: const Icon(Icons.palette_outlined),
                label: const Text('Ranglarni kiritish'),
              ),
            ),
        ],
      ),
    );
  }
}

class _LineCtrl {
  _LineCtrl(String name, String qty)
    : name = TextEditingController(text: name),
      qty = TextEditingController(text: qty);

  final TextEditingController name;
  final TextEditingController qty;

  void dispose() {
    name.dispose();
    qty.dispose();
  }
}

/// Rang nomi + soni qatorlarini kiritish oynasi.
class _ColorsSheet extends StatefulWidget {
  const _ColorsSheet({
    required this.modelName,
    required this.maxQty,
    required this.initial,
  });

  final String modelName;
  final int maxQty;
  final List<StockColorLine> initial;

  @override
  State<_ColorsSheet> createState() => _ColorsSheetState();
}

class _ColorsSheetState extends State<_ColorsSheet> {
  late final List<_LineCtrl> _rows = [
    for (final c in widget.initial) _LineCtrl(c.name, '${c.qty}'),
    if (widget.initial.isEmpty) _LineCtrl('', ''),
  ];

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  int get _sum =>
      _rows.fold<int>(0, (a, r) => a + (int.tryParse(r.qty.text.trim()) ?? 0));

  void _save() {
    final lines = <StockColorLine>[];
    for (final r in _rows) {
      final name = r.name.text.trim();
      final qty = int.tryParse(r.qty.text.trim()) ?? 0;
      if (name.isEmpty || qty <= 0) continue;
      lines.add(StockColorLine(name, qty));
    }
    Navigator.of(context).pop(lines);
  }

  @override
  Widget build(BuildContext context) {
    final sum = _sum;
    final over = sum > widget.maxQty;
    final rest = widget.maxQty - sum;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.modelName,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              'Jami: ${widget.maxQty} dona',
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < _rows.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ColorPickerField(controller: _rows[i].name),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _rows[i].qty,
                            style: const TextStyle(fontSize: 20),
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Soni',
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Olib tashlash',
                          constraints: const BoxConstraints(
                            minWidth: 48,
                            minHeight: 48,
                          ),
                          onPressed: () => setState(() {
                            _rows.removeAt(i).dispose();
                          }),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    if (i < _rows.length - 1) const Divider(height: 24),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  textStyle: const TextStyle(fontSize: 15),
                ),
                onPressed: () => setState(() => _rows.add(_LineCtrl('', ''))),
                icon: const Icon(Icons.add),
                label: const Text("Rang qo'shish"),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              over
                  ? "Jami sondan ${sum - widget.maxQty} dona ko'p"
                  : 'Rangsiz: $rest',
              style: TextStyle(
                fontSize: 17,
                color: over ? scheme.error : null,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                textStyle: const TextStyle(fontSize: 17),
              ),
              onPressed: over ? null : _save,
              child: const Text('Saqlash'),
            ),
          ],
        ),
      ),
    );
  }
}
