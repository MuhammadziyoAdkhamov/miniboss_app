import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/model_label.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/auth/session.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/ios_kit.dart';
import '../../../core/widgets/save_button.dart';
import '../../../theme/tokens.dart';
import '../../production/data/production_repository.dart';
import '../../production/domain/production.dart';
import '../domain/sale.dart';
import '../sales_providers.dart';
import '../sales_strings.dart';

final sellersProvider = FutureProvider.autoDispose<List<SellerRef>>(
  (ref) => ref.watch(productionRepositoryProvider).sellers(),
);

/// Sotuvchilardagi (omborchi bergan, hali sotilmagan) mahsulot.
final heldProvider = FutureProvider.autoDispose<List<HeldRow>>(
  (ref) => ref
      .watch(productionRepositoryProvider)
      .held(filialId: ref.watch(selectedFilialProvider)),
);

/// "Sotuvchiga berish" yoki "Qaytarish" oynasi. Saqlansa `true`.
Future<bool> showHandoverSheet(
  BuildContext context, {
  required bool give,
  int? sellerId,
  HeldRow? from,
}) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: _HandoverSheet(give: give, sellerId: sellerId, from: from),
    ),
  );
  return ok ?? false;
}

class _Line {
  _Line([this.modelId]);

  int? modelId;
  final qty = TextEditingController();
}

class _HandoverSheet extends ConsumerStatefulWidget {
  const _HandoverSheet({required this.give, this.sellerId, this.from});

  final bool give;
  final int? sellerId;
  final HeldRow? from;

  @override
  ConsumerState<_HandoverSheet> createState() => _HandoverSheetState();
}

class _HandoverSheetState extends ConsumerState<_HandoverSheet>
    with SaveFormMixin {
  late int? _seller = widget.from?.sellerId ?? widget.sellerId;
  late final _lines = [_Line(widget.from?.modelId)];
  DateTime _date = today();

  @override
  void initState() {
    super.initState();
    final f = widget.from;
    if (f != null) _lines.first.qty.text = '${f.qty}';
  }

  @override
  void dispose() {
    for (final l in _lines) {
      l.qty.dispose();
    }
    super.dispose();
  }

  int? get _filial =>
      widget.from?.filialId ??
      ref.read(selectedFilialProvider) ??
      ref.read(currentUserProvider)?.filialId;

  /// Tanlash mumkin bo'lgan model → qoldiq.
  Map<int, (String, int)> _available(List<StockRow> stock, List<HeldRow> held) {
    final out = <int, (String, int)>{};
    final filial = _filial;
    if (widget.give) {
      for (final r in stock) {
        if (filial != null && r.filialId != filial) continue;
        final old = out[r.modelId];
        out[r.modelId] = (
          ref.watch(modelLabelProvider)(r.modelId, r.modelName),
          (old?.$2 ?? 0) + r.qty,
        );
      }
    } else {
      for (final r in held) {
        if (r.sellerId != _seller) continue;
        if (filial != null && r.filialId != filial) continue;
        final old = out[r.modelId];
        out[r.modelId] = (r.label, (old?.$2 ?? 0) + r.qty);
      }
    }
    out.removeWhere((_, v) => v.$2 <= 0);
    return out;
  }

  Future<void> _save(Map<int, (String, int)> avail) async {
    final seller = _seller;
    final filial = _filial;
    if (seller == null || filial == null) {
      formKey.currentState?.validate();
      if (filial == null) showSnack(context, 'Avval tepada filialni tanlang');
      return;
    }
    final items = [
      for (final l in _lines)
        if (l.modelId != null && (parseIntInput(l.qty.text) ?? 0) > 0)
          (l.modelId!, parseIntInput(l.qty.text)!),
    ];
    final ok = await runSave(
      (key) => ref
          .read(productionRepositoryProvider)
          .handover(
            sellerId: seller,
            filialId: filial,
            date: _date,
            give: widget.give,
            items: items,
            key: key,
          ),
      codeToField: const {'INSUFFICIENT_STOCK': 'items'},
    );
    if (!ok || !mounted) return;
    final total = items.fold(0, (a, e) => a + e.$2);
    showSnack(
      context,
      widget.give
          ? 'Sotuvchiga berildi: ${groupDigits(total)} dona'
          : 'Omborga qaytdi: ${groupDigits(total)} dona',
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sellers = ref.watch(sellersProvider);
    final stock = ref.watch(finishedStockProvider).value ?? const [];
    final held = ref.watch(heldProvider).value ?? const [];
    final list = sellers.value ?? const <SellerRef>[];
    if (_seller == null && list.length == 1) _seller = list.first.id;
    final avail = _available(stock, held);
    var anyOver = false;
    final used = {for (final l in _lines) l.modelId};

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
                Text(
                  widget.give ? 'Sotuvchiga berish' : 'Sotuvchidan qaytarish',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                AppDropdown<int>(
                  label: 'Sotuvchi',
                  required: true,
                  value: _seller,
                  items: [for (final s in list) s.id],
                  itemLabel: (id) =>
                      list.firstWhere((s) => s.id == id).fullName,
                  onChanged: (v) => setState(() => _seller = v),
                ),
                if (avail.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      widget.give
                          ? 'Omborda mahsulot yo\'q'
                          : 'Bu sotuvchida mahsulot yo\'q',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                for (var i = 0; i < _lines.length; i++)
                  Builder(
                    builder: (context) {
                      final line = _lines[i];
                      final max = avail[line.modelId]?.$2;
                      final qty = parseIntInput(line.qty.text) ?? 0;
                      final over = max != null && qty > max;
                      anyOver = anyOver || over;
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: AppDropdown<int>(
                              label: 'Model',
                              required: true,
                              value: line.modelId,
                              items: [
                                for (final id in avail.keys)
                                  if (id == line.modelId || !used.contains(id))
                                    id,
                              ],
                              itemLabel: (id) =>
                                  '${avail[id]!.$1} — ${groupDigits(avail[id]!.$2)}',
                              onChanged: (v) => setState(() {
                                line.modelId = v;
                                if (line.qty.text.isEmpty && v != null) {
                                  line.qty.text = '${avail[v]!.$2}';
                                }
                              }),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: AppTextField(
                              controller: line.qty,
                              label: 'Dona',
                              required: true,
                              keyboardType: TextInputType.number,
                              inputFormatters: [digitsOnly],
                              onChanged: (_) => setState(() {}),
                              errorText: over
                                  ? 'Ko\'pi bilan ${groupDigits(max)}'
                                  : null,
                              serverError: i == 0 ? err('items') : null,
                              validator: (v) =>
                                  (parseIntInput(v ?? '') ?? 0) <= 0
                                  ? 'Kiriting'
                                  : null,
                            ),
                          ),
                          if (_lines.length > 1)
                            IconButton(
                              icon: Icon(
                                CupertinoIcons.minus_circle_fill,
                                color: theme.colorScheme.error,
                              ),
                              onPressed: () => setState(
                                () => _lines.removeAt(i).qty.dispose(),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                if (_lines.length < avail.length)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      icon: const Icon(CupertinoIcons.add_circled),
                      label: const Text('Yana model'),
                      onPressed: () => setState(() => _lines.add(_Line())),
                    ),
                  ),
                DateField(
                  label: 'Sana',
                  value: _date,
                  onChanged: (d) => setState(() => _date = d),
                  serverError: err('date'),
                ),
              ],
            ),
          ),
          SaveButton(
            label: widget.give ? 'Berish' : 'Qaytarish',
            onPressed: anyOver || avail.isEmpty ? null : () => _save(avail),
            saving: saving,
          ),
        ],
      ),
    );
  }
}

/// Sotuvchilardagi mahsulot ro'yxati (sotuvchi bo'yicha guruhlangan).
class HeldList extends ConsumerWidget {
  const HeldList({super.key, required this.readOnly});

  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(heldProvider);
    final theme = Theme.of(context);
    Future<void> refresh() => ref.refresh(heldProvider.future);
    return RefreshIndicator(
      onRefresh: refresh,
      child: AsyncBody<List<HeldRow>>(
        value: value,
        onRetry: refresh,
        isEmpty: (rows) => rows.every((r) => r.qty <= 0),
        empty: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(
              height: 360,
              child: EmptyState(
                text: 'Sotuvchilarda mahsulot yo\'q',
                icon: CupertinoIcons.person_2,
              ),
            ),
          ],
        ),
        data: (rows) {
          final bySeller = <int, List<HeldRow>>{};
          for (final r in rows.where((r) => r.qty > 0)) {
            bySeller.putIfAbsent(r.sellerId, () => []).add(r);
          }
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
            children: [
              for (final e in bySeller.entries)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                e.value.first.sellerName,
                                style: theme.textTheme.titleLarge,
                              ),
                              ValueLine(
                                'Jami',
                                SalesStrings.pcs(
                                  e.value.fold(0, (a, r) => a + r.qty),
                                ),
                                strong: true,
                              ),
                            ],
                          ),
                        ),
                        for (final r in e.value)
                          InkWell(
                            onLongPress: readOnly
                                ? null
                                : () async {
                                    if (await showHandoverSheet(
                                      context,
                                      give: false,
                                      from: r,
                                    )) {
                                      ref.invalidate(heldProvider);
                                      ref.invalidate(finishedStockProvider);
                                    }
                                  },
                            child: Container(
                              constraints: const BoxConstraints(
                                minHeight: kMinTap,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              alignment: Alignment.center,
                              child: ValueLine(
                                r.label,
                                SalesStrings.pcs(r.qty),
                              ),
                            ),
                          ),
                        if (!readOnly)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(48),
                              ),
                              icon: const Icon(CupertinoIcons.arrow_uturn_left),
                              label: const Text('Omborga qaytarish'),
                              onPressed: () async {
                                if (await showHandoverSheet(
                                  context,
                                  give: false,
                                  sellerId: e.key,
                                )) {
                                  ref.invalidate(heldProvider);
                                  ref.invalidate(finishedStockProvider);
                                }
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
