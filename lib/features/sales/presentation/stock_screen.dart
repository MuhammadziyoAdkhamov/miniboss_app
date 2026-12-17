import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/model_label.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/auth/session.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/ios_kit.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../batches/data/batch_providers.dart';
import '../../models/domain/garment_model.dart';
import '../domain/sale.dart';
import '../sales_providers.dart';
import '../sales_strings.dart';
import 'handover.dart';
import 'stock_colors.dart';
import '../../../core/widgets/app_segmented.dart';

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
    final label = ref.watch(modelLabelProvider);
    final modelColors = {
      for (final GarmentModel g
          in ref.watch(activeModelsProvider).value ?? const <GarmentModel>[])
        g.id: g.color,
    };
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
              child: AppSegmented<bool>(
                groupValue: _held,
                children: const {
                  false: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      'Omborda',
                      style: TextStyle(fontSize: AppFont.body),
                    ),
                  ),
                  true: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      'Sotuvchilarda',
                      style: TextStyle(fontSize: AppFont.body),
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
                      // Har filialda jami nechta: bir qarashda ko'rinsin.
                      final perFilial = <int, int>{
                        for (final id in filials.keys) id: 0,
                      };
                      for (final m in models) {
                        m.byFilial.forEach(
                          (id, q) => perFilial[id] = (perFilial[id] ?? 0) + q,
                        );
                      }
                      final filialIds = perFilial.keys.toList()..sort();
                      return RefreshIndicator(
                        onRefresh: refresh,
                        child: ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 112),
                          itemCount: models.length + 1,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpace.md),
                          itemBuilder: (context, i) {
                            final p = context.appPalette;
                            if (i == 0) {
                              return SectionCard(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Jami: ${SalesStrings.pcs(total)}',
                                      style: TextStyle(
                                        fontSize: AppFont.headlineLarge,
                                        fontWeight: FontWeight.w800,
                                        color: p.text,
                                      ),
                                    ),
                                    Text(
                                      '${models.length} xil model',
                                      style: TextStyle(
                                        fontSize: AppFont.body,
                                        color: p.muted,
                                      ),
                                    ),
                                    if (filialIds.length > 1) ...[
                                      const SizedBox(height: AppSpace.sm),
                                      for (final id in filialIds)
                                        ValueLine(
                                          unbroken(filials[id] ?? '#$id'),
                                          SalesStrings.pcs(perFilial[id]!),
                                          strong: perFilial[id]! > 0,
                                        ),
                                    ],
                                  ],
                                ),
                              );
                            }
                            final m = models[i - 1];
                            final places = m.byFilial.entries
                                .where((e) => e.value != 0)
                                .toList();
                            String nameOf(int id) =>
                                unbroken(filials[id] ?? '#$id');
                            // Bosilganda ochiladi: ranglar va harakatlar.
                            return Material(
                              color: p.surface,
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              clipBehavior: Clip.antiAlias,
                              child: ExpansionTile(
                                key: PageStorageKey('stock_model_${m.modelId}'),
                                // Ranglar yashirinmasin: ochiq turadi.
                                initiallyExpanded: true,
                                minTileHeight: 64,
                                shape: const Border(),
                                collapsedShape: const Border(),
                                title: Text(
                                  'Model: ${label(m.modelId, m.modelName)}',
                                  style: const TextStyle(
                                    fontSize: AppFont.title,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      SalesStrings.pcs(m.qty),
                                      style: TextStyle(
                                        fontSize: AppFont.headline,
                                        fontWeight: FontWeight.w800,
                                        color: p.text,
                                      ),
                                    ),
                                    if (places.length == 1)
                                      Text(nameOf(places.single.key))
                                    else
                                      for (final e in places)
                                        ValueLine(
                                          nameOf(e.key),
                                          SalesStrings.pcs(e.value),
                                        ),
                                  ],
                                ),
                                children: [
                                  StockColorsSection(
                                    modelId: m.modelId,
                                    modelName: label(m.modelId, m.modelName),
                                    qty: m.qty,
                                    filialIds: m.byFilial.keys.toList(),
                                    readOnly: readOnly,
                                    color: modelColors[m.modelId],
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      8,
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
                                            fontSize: AppFont.body,
                                          ),
                                        ),
                                        onPressed: () =>
                                            Navigator.of(context).push(
                                              MaterialPageRoute<void>(
                                                builder: (_) =>
                                                    StockMovesScreen(
                                                      modelId: m.modelId,
                                                      modelName: label(
                                                        m.modelId,
                                                        m.modelName,
                                                      ),
                                                    ),
                                              ),
                                            ),
                                        icon: const Icon(Icons.swap_vert),
                                        label: const Text('Harakatlar'),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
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
    final p = context.appPalette;
    // Managerlar sotuvni ko'rmaydi: faqat ishlab chiqarish va topshirishlar.
    final hideSales = isManagerRole(ref.watch(currentUserProvider)?.role);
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
        separated: !hideSales,
        itemBuilder: (context, m) {
          if (hideSales && m.reason.startsWith('sale')) {
            return const SizedBox.shrink();
          }
          final d = parseApiDate(m.date);
          final plus = m.qtyDelta > 0;
          final tone = context.inkOf(plus ? p.success : p.danger);
          return ListTile(
            leading: Icon(
              plus ? Icons.south_west : Icons.north_east,
              color: tone,
            ),
            title: Text(SalesStrings.reason(m.reason)),
            subtitle: Text(
              [
                d == null ? m.date : formatDate(d),
                if (m.filialId != null) filials[m.filialId] ?? '#${m.filialId}',
              ].join(' · '),
            ),
            trailing: Text(
              '${plus ? '+' : '−'}${groupDigits(m.qtyDelta.abs())} dona',
              style: TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w700,
                color: tone,
              ),
            ),
          );
        },
      ),
    );
  }
}
