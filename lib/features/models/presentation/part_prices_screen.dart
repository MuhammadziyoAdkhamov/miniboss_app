/// Model narx jadvali: bo'lim (bosqich) × qism (TZ 2-versiya, 3-band).
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/stage.dart';
import '../../../core/format/money.dart';
import '../../../core/shared/shared_docs.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../domain/garment_model.dart';

/// Bitta model uchun qism narxlari jadvali.
class PartPricesScreen extends ConsumerStatefulWidget {
  const PartPricesScreen({super.key, required this.model});

  final GarmentModel model;

  @override
  ConsumerState<PartPricesScreen> createState() => _PartPricesScreenState();
}

class _PartPricesScreenState extends ConsumerState<PartPricesScreen> {
  static const _cellWidth = 80.0;
  static const _stageWidth = 92.0;
  static const _totalWidth = 100.0;

  late final List<Stage> _stages;
  late final List<String> _parts;

  /// `_ctrl[bosqich][qism]` — katakdagi narx.
  final Map<String, Map<String, TextEditingController>> _ctrl = {};
  bool _loading = true;
  bool _saving = false;

  /// O'qib bo'lmadi: bo'sh jadval saqlanib ketmasin.
  Object? _error;

  DocRef get _doc => docRef('part_prices', entityId: widget.model.id);

  @override
  void initState() {
    super.initState();
    final m = widget.model;
    _stages = [
      for (final s in Stage.values)
        if (m.stageOf(s)?.enabled ?? false) s,
    ];
    final parts = [...m.parts]..sort((a, b) => a.sort.compareTo(b.sort));
    _parts = parts.isEmpty ? const ['Butun'] : [for (final p in parts) p.name];
    for (final s in _stages) {
      _ctrl[s.api] = {for (final p in _parts) p: TextEditingController()};
    }
    _load();
  }

  Future<void> _load() async {
    try {
      final docs = ref.read(sharedDocsProvider);
      final data = await docs.load(
        _doc,
        legacy: docs.legacyKey('demo_part_prices_${widget.model.id}'),
      );
      if (!mounted) return;
      if (data is Map) {
        for (final s in _stages) {
          final row = data[s.api];
          if (row is! Map) continue;
          for (final p in _parts) {
            final v = (row[p] as num?)?.toInt() ?? 0;
            if (v > 0) _ctrl[s.api]![p]!.text = groupDigits(v);
          }
        }
      }
      _error = null;
    } on Object catch (e) {
      _error = e;
    }
    if (mounted) setState(() => _loading = false);
  }

  int _cell(Stage s, String p) => parseIntInput(_ctrl[s.api]![p]!.text) ?? 0;

  int _rowSum(Stage s) => _parts.fold(0, (a, p) => a + _cell(s, p));

  Future<void> _save() async {
    setState(() => _saving = true);
    final data = {
      for (final s in _stages) s.api: {for (final p in _parts) p: _cell(s, p)},
    };
    try {
      await ref.read(sharedDocsProvider).save(_doc, data);
      if (mounted) showSnack(context, 'Saqlandi');
    } on Object catch (e) {
      if (mounted) showFailure(context, e);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    for (final row in _ctrl.values) {
      for (final c in row.values) {
        c.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const head = TextStyle(fontSize: 15, fontWeight: FontWeight.w600);
    const body = TextStyle(fontSize: 16);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Qism narxlari'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? ErrorState(
              error: _error!,
              onRetry: () {
                setState(() => _loading = true);
                _load();
              },
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(widget.model.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: 16),
                if (_stages.isEmpty)
                  const Text('Modelda yoqilgan bo\'lim yo\'q', style: body)
                else
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const SizedBox(
                              width: _stageWidth,
                              child: Text('Bo\'lim', style: head),
                            ),
                            for (final p in _parts)
                              SizedBox(
                                width: _cellWidth,
                                child: Text(
                                  p,
                                  style: head,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            const SizedBox(
                              width: _totalWidth,
                              child: Text(
                                'Komplekt',
                                style: head,
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ],
                        ),
                        const Divider(),
                        for (final s in _stages)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: _stageWidth,
                                  child: Text(s.title, style: body),
                                ),
                                for (final p in _parts)
                                  SizedBox(
                                    width: _cellWidth,
                                    child: Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: TextField(
                                        controller: _ctrl[s.api]![p],
                                        style: body,
                                        keyboardType: TextInputType.number,
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                        decoration: const InputDecoration(
                                          isDense: false,
                                          hintText: '0',
                                          border: OutlineInputBorder(),
                                          constraints: BoxConstraints(
                                            minHeight: 48,
                                          ),
                                        ),
                                        onChanged: (_) => setState(() {}),
                                      ),
                                    ),
                                  ),
                                SizedBox(
                                  width: _totalWidth,
                                  child: Text(
                                    formatSum(_rowSum(s)),
                                    style: head,
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              textStyle: const TextStyle(fontSize: 17),
            ),
            onPressed: _saving || _loading || _error != null || _stages.isEmpty ? null : _save,
            child: _saving
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Saqlash'),
          ),
        ),
      ),
    );
  }
}
