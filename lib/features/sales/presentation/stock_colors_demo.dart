import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/widgets/color_picker.dart';

/// Bitta rang qatori: nomi va soni (DEMO).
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

/// Model ranglarini qurilmada saqlash (DEMO: serverda rang hali yo'q).
class StockColorsDemoStore {
  static const _storage = FlutterSecureStorage();

  static String _key(int modelId) => 'demo_stock_colors_$modelId';

  static Future<List<StockColorLine>> load(int modelId) async {
    try {
      final raw = await _storage.read(key: _key(modelId));
      if (raw == null || raw.isEmpty) return const [];
      final data = jsonDecode(raw);
      if (data is! List) return const [];
      return data
          .map(StockColorLine.fromJson)
          .whereType<StockColorLine>()
          .where((c) => c.qty > 0)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<void> save(int modelId, List<StockColorLine> lines) async {
    if (lines.isEmpty) {
      await _storage.delete(key: _key(modelId));
      return;
    }
    await _storage.write(
      key: _key(modelId),
      value: jsonEncode(lines.map((c) => c.toJson()).toList()),
    );
  }
}

/// Model qatori ochilganda ko'rinadigan rang bo'limi (DEMO).
class StockColorsSection extends StatefulWidget {
  const StockColorsSection({
    super.key,
    required this.modelId,
    required this.modelName,
    required this.qty,
    required this.readOnly,
    this.color,
  });

  final int modelId;
  final String modelName;

  /// Modelning o'z rangi (bo'lsa): ajratilmagan qoldiq shu nomda ko'rinadi.
  final String? color;
  final int qty;
  final bool readOnly;

  @override
  State<StockColorsSection> createState() => _StockColorsSectionState();
}

class _StockColorsSectionState extends State<StockColorsSection> {
  List<StockColorLine>? _lines;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final lines = await StockColorsDemoStore.load(widget.modelId);
    if (mounted) setState(() => _lines = lines);
  }

  Future<void> _edit() async {
    final result = await showModalBottomSheet<List<StockColorLine>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ColorsSheet(
        modelName: widget.modelName,
        maxQty: widget.qty,
        initial: _lines ?? const [],
      ),
    );
    if (result == null) return;
    await StockColorsDemoStore.save(widget.modelId, result);
    if (mounted) setState(() => _lines = result);
  }

  @override
  Widget build(BuildContext context) {
    final lines = _lines;
    final theme = Theme.of(context);
    if (lines == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final used = lines.fold<int>(0, (a, c) => a + c.qty);
    final rest = widget.qty - used;
    final shown = [
      ...lines,
      if (rest > 0 || lines.isEmpty)
        StockColorLine(
          (widget.color ?? '').trim().isEmpty
              ? 'Rangsiz'
              : widget.color!.trim(),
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
          Row(
            children: [
              Text(
                'Ranglar',
                style: theme.textTheme.titleSmall?.copyWith(fontSize: 15),
              ),
              const SizedBox(width: 8),
              const DemoBadge(),
            ],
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
          if (!widget.readOnly)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  textStyle: const TextStyle(fontSize: 15),
                ),
                onPressed: _edit,
                icon: const Icon(Icons.palette_outlined),
                label: const Text('Ranglarni kiritish'),
              ),
            ),
        ],
      ),
    );
  }
}

/// Kichik to'q sariq "Demo" belgisi.
class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange),
      ),
      child: const Text(
        'Demo',
        style: TextStyle(
          fontSize: 13,
          color: Colors.deepOrange,
          fontWeight: FontWeight.w600,
        ),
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
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.modelName,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const DemoBadge(),
              ],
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
