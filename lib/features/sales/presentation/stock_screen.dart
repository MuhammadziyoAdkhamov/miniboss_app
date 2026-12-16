import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/dio_client.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/format/date.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/detail_sheet.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../domain/sale.dart';
import '../sales_providers.dart';
import '../sales_strings.dart';
import 'handover.dart';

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

/// Ombor harakati sababi (Tafsilot oynasi uchun).
String _moveReason(String r) => switch (r) {
  'to_seller' => 'Sotuvchiga berildi',
  'from_seller' => 'Sotuvchidan qaytdi',
  _ => SalesStrings.reason(r),
};

String _signedPcs(int n) => '${n > 0 ? '+' : ''}${SalesStrings.pcs(n)}';

DetailRow _moveRow(Map<String, dynamic> e, Map<int, String>? filials) {
  final qty = switch (e['qty_delta']) {
    final num n => n.toInt(),
    _ => 0,
  };
  final date = switch (e['date']) {
    final String s => s,
    _ => '',
  };
  final d = parseApiDate(date);
  final seller = e['seller_name'];
  final fid = e['filial_id'];
  return DetailRow(
    date: d == null ? date : formatDate(d),
    title: _moveReason(switch (e['reason']) {
      final String s => s,
      _ => '',
    }),
    subtitle: [
      if (seller is String && seller.isNotEmpty) seller,
      if (filials != null && fid is int) filials[fid] ?? '#$fid',
    ].join(' · '),
    value: _signedPcs(qty),
    amount: qty,
  );
}

/// Filial omboridagi model harakatlari (`GET /stock/moves`, 100 tadan,
/// ko'pi bilan 5 sahifa). Hammasi olinmasa, qolgani bitta "Oldingi
/// harakatlar" qatoriga yig'iladi — "Jami" ombordagi [expected] ga teng.
Future<List<DetailRow>> _loadMoves(
  ApiClient api, {
  required int modelId,
  required int? filialId,
  required int expected,
  required Map<int, String> filials,
}) async {
  final items = <Map<String, dynamic>>[];
  var total = 0;
  for (var page = 1; page <= 5; page++) {
    final res = await api.get<Map<String, dynamic>>(
      '/stock/moves',
      query: {
        'model_id': modelId,
        'filial_id': filialId,
        'location': 'filial',
        'limit': 100,
        'page': page,
      },
    );
    final chunk = [
      for (final e in res['items'] as List<dynamic>? ?? const <dynamic>[])
        e as Map<String, dynamic>,
    ];
    items.addAll(chunk);
    total = switch (res['total']) {
      final num n => n.toInt(),
      _ => items.length,
    };
    if (chunk.isEmpty || items.length >= total) break;
  }
  final rows = [
    for (final e in items) _moveRow(e, filialId == null ? filials : null),
  ];
  final rest = total - items.length;
  if (rest > 0) {
    final shown = rows.fold<int>(0, (a, r) => a + r.amount.toInt());
    final diff = expected - shown;
    rows.add(
      DetailRow(
        date: '',
        title: 'Oldingi harakatlar',
        subtitle: 'yana $rest ta yozuv',
        value: _signedPcs(diff),
        amount: diff,
      ),
    );
  }
  return rows;
}

/// Tayyor mahsulot ombori (TZ 6.8). Faqat o'qish.
class StockScreen extends ConsumerStatefulWidget {
  const StockScreen({super.key});

  @override
  ConsumerState<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends ConsumerState<StockScreen> {
  bool _held = false;

  /// Model qoldig'i bosilganda: "Tafsilot" oynasi (Jami = qoldiq).
  void _showMoves(_ModelStock m) {
    final api = ref.read(apiClientProvider);
    final filialId = ref.read(selectedFilialProvider);
    final filials = ref.read(filialNamesProvider);
    unawaited(
      showDetailSheet(
        context,
        title: '${m.modelName} · omborda ${m.qty}',
        load: () => _loadMoves(
          api,
          modelId: m.modelId,
          filialId: filialId,
          expected: m.qty,
          filials: filials,
        ),
        formatTotal: (t) => SalesStrings.pcs(t.toInt()),
      ),
    );
  }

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
                              return ListTile(
                                title: Text(
                                  SalesStrings.total,
                                  style: theme.textTheme.titleMedium,
                                ),
                                trailing: Text(
                                  SalesStrings.pcs(total),
                                  style: theme.textTheme.titleMedium,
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
                            return ListTile(
                              minTileHeight: 64,
                              leading: const CircleAvatar(
                                child: Icon(Icons.checkroom_outlined),
                              ),
                              title: Text(m.modelName),
                              subtitle: sub.isEmpty ? null : Text(sub),
                              trailing: TappableNumber(
                                text: SalesStrings.pcs(m.qty),
                                style: theme.textTheme.titleMedium,
                                semanticLabel:
                                    '${m.modelName}: ${SalesStrings.pcs(m.qty)}',
                                onTap: () => _showMoves(m),
                              ),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => StockMovesScreen(
                                    modelId: m.modelId,
                                    modelName: m.modelName,
                                  ),
                                ),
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
