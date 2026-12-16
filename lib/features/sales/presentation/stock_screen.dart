import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/format/date.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../batches/data/batch_providers.dart';
import '../../models/domain/garment_model.dart';
import '../domain/sale.dart';
import '../sales_providers.dart';
import '../sales_strings.dart';
import 'handover.dart';
import 'stock_colors.dart';

/// Model bo'yicha jamlangan qoldiq.
class _ModelStock {
  _ModelStock(this.modelId, this.modelName);

  final int modelId;
  final String modelName;
  int qty = 0;
  final Map<int, int> byFilial = {};
}

List<_ModelStock> _group(List<StockRow> rows) {
  final map = <int, _ModelStock>{};
  for (final r in rows) {
    final m = map.putIfAbsent(
      r.modelId,
      () => _ModelStock(r.modelId, r.modelName),
    );
    m.qty += r.qty;
    m.byFilial[r.filialId] = (m.byFilial[r.filialId] ?? 0) + r.qty;
  }
  final list = map.values.toList()
    ..sort(
      (a, b) => a.modelName.toLowerCase().compareTo(b.modelName.toLowerCase()),
    );
  return list;
}

/// Tayyor mahsulot ombori (TZ 6.8). Faqat o'qish.
class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({super.key});

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends ConsumerState<StockScreen> {
  bool _held = false;

  Future<void> _give() async {
    if (await showHandoverSheet(context, give: true)) {
      ref.invalidate(finishedStockProvider);
      ref.invalidate(heldProvider);
      if (mounted) setState(() => _held = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final readOnly = ref.watch(readOnlyProvider(AppSection.stock));
    final value = ref.watch(finishedStockProvider);
    final filials = ref.watch(filialNamesProvider);
    final modelColors = {
      for (final GarmentModel g
          in ref.watch(activeModelsProvider).value ?? const <GarmentModel>[])
        g.id: g.color,
    };
    final theme = Theme.of(context);
    Future<void> refresh() => ref.refresh(finishedStockProvider.future);
    return SectionScaffold(
      section: AppSection.stock,
      title: l.sectionStock,
      fab: readOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: _give,
              icon: const Icon(CupertinoIcons.person_crop_circle_badge_plus),
              label: const Text('Sotuvchiga berish'),
            ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: SizedBox(
              width: double.infinity,
              child: CupertinoSlidingSegmentedControl<bool>(
                groupValue: _held,
                children: const {
                  false: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text('Omborda', style: TextStyle(fontSize: 17)),
                  ),
                  true: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      'Sotuvchilarda',
                      style: TextStyle(fontSize: 17),
                    ),
                  ),
                },
                onValueChanged: (v) => setState(() => _held = v ?? false),
              ),
            ),
          ),
          Expanded(
            child: _held
                ? HeldList(readOnly: readOnly)
                : AsyncBody<List<StockRow>>(
                    value: value,
                    onRetry: refresh,
                    isEmpty: (rows) => rows.every((r) => r.qty == 0),
                    empty: RefreshIndicator(
                      onRefresh: refresh,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: const [
                          SizedBox(
                            height: 360,
                            child: EmptyState(
                              text: SalesStrings.finishedEmpty,
                              icon: Icons.inventory_2_outlined,
                            ),
                          ),
                        ],
                      ),
                    ),
                    data: (rows) {
                      final models = _group(rows)
                          .where((m) => m.qty != 0)
                          .toList();
                      final total = models.fold<int>(0, (a, m) => a + m.qty);
                      return RefreshIndicator(
                        onRefresh: refresh,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 32),
                          itemCount: models.length + 1,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, indent: 16),
                          itemBuilder: (context, i) {
                            if (i == 0) {
                              return Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  12,
                                  16,
                                  16,
                                ),
                                child: Text(
                                  'Omborda: $total · ${models.length} model',
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              );
                            }
                            final m = models[i - 1];
                            final sub = m.byFilial.entries
                                .where((e) => e.value != 0)
                                .map(
                                  (e) =>
                                      '${filials[e.key] ?? '#${e.key}'}: ${e.value}',
                                )
                                .join(' · ');
                            // Bosilganda ochiladi: ranglar va harakatlar.
                            return ExpansionTile(
                              key: PageStorageKey('stock_model_${m.modelId}'),
                              minTileHeight: 64,
                              shape: const Border(),
                              collapsedShape: const Border(),
                              leading: const CircleAvatar(
                                child: Icon(Icons.checkroom_outlined),
                              ),
                              title: Text(
                                m.modelName,
                                style: const TextStyle(fontSize: 17),
                              ),
                              subtitle: sub.isEmpty
                                  ? null
                                  : Text(
                                      sub,
                                      style: const TextStyle(fontSize: 15),
                                    ),
                              trailing: Text(
                                '${m.qty}',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              children: [
                                StockColorsSection(
                                  modelId: m.modelId,
                                  modelName: m.modelName,
                                  qty: m.qty,
                                  filialIds: m.byFilial.keys.toList(),
                                  readOnly: readOnly,
                                  color: modelColors[m.modelId],
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    64,
                                    0,
                                    16,
                                    8,
                                  ),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: TextButton.icon(
                                      style: TextButton.styleFrom(
                                        minimumSize: const Size(48, 48),
                                        textStyle: const TextStyle(
                                          fontSize: 15,
                                        ),
                                      ),
                                      onPressed: () =>
                                          Navigator.of(context).push(
                                            MaterialPageRoute<void>(
                                              builder: (_) => StockMovesScreen(
                                                modelId: m.modelId,
                                                modelName: m.modelName,
                                              ),
                                            ),
                                          ),
                                      icon: const Icon(Icons.swap_vert),
                                      label: const Text('Harakatlar'),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Model bo'yicha ombor harakatlari (`GET /stock/moves?model_id=`).
class StockMovesScreen extends ConsumerWidget {
  const StockMovesScreen({
    super.key,
    required this.modelId,
    required this.modelName,
  });

  final int modelId;
  final String modelName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filial = ref.watch(selectedFilialProvider);
    final filials = ref.watch(filialNamesProvider);
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(modelName)),
      body: QueryList<StockMove>(
        query: PagedQuery('/stock/moves', {
          'model_id': modelId,
          'filial_id': filial,
        }, StockMove.fromJson),
        empty: const EmptyState(
          text: SalesStrings.movesEmpty,
          icon: Icons.swap_vert,
        ),
        itemBuilder: (context, m) {
          final d = parseApiDate(m.date);
          final plus = m.qtyDelta > 0;
          return ListTile(
            leading: Icon(
              plus ? Icons.south_west : Icons.north_east,
              color: plus ? Colors.green : scheme.error,
            ),
            title: Text(SalesStrings.reason(m.reason)),
            subtitle: Text(
              [
                d == null ? m.date : formatDate(d),
                if (m.filialId != null) filials[m.filialId] ?? '#${m.filialId}',
              ].join(' · '),
            ),
            trailing: Text(
              '${plus ? '+' : ''}${m.qtyDelta} dona',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: plus ? Colors.green : scheme.error,
              ),
            ),
          );
        },
      ),
    );
  }
}
