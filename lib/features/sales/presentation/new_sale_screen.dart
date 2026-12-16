import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/model_label.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../core/widgets/save_button.dart';
import '../../../core/widgets/search_row.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/sale.dart';
import '../sales_providers.dart';
import '../sales_strings.dart';
import 'clients_screen.dart';
import 'seller_stock_screen.dart';

/// Sotuv qatori (2-qadam).
class _Row {
  SellerStockRow? model;
  int? filialId;
  final qty = TextEditingController();
  final price = TextEditingController();
  Currency currency = Currency.uzs;

  int get qtyValue => parseIntInput(qty.text) ?? 0;
  Decimal? get priceValue => parseDecimal(price.text);

  void dispose() {
    qty.dispose();
    price.dispose();
  }
}

/// Yangi sotuv (TZ 6.9): 1) mijoz, 2) mahsulotlar, 3) jami va "Saqlash".
class NewSaleScreen extends ConsumerStatefulWidget {
  const NewSaleScreen({super.key});

  @override
  ConsumerState<NewSaleScreen> createState() => _NewSaleScreenState();
}

class _NewSaleScreenState extends ConsumerState<NewSaleScreen>
    with SaveFormMixin {
  int _step = 0;
  Client? _client;
  String _q = '';
  final List<_Row> _rows = [_Row()];
  DateTime _date = today();
  final _note = TextEditingController();

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    _note.dispose();
    super.dispose();
  }

  // ---- 2-qadam tekshiruvi ----

  int _available(_Row r) {
    final m = r.model;
    if (m == null) return 0;
    if (r.filialId == null) return m.qty;
    return m.byFilial
        .where((f) => f.filialId == r.filialId)
        .fold(0, (a, f) => a + f.qty);
  }

  /// Qatordagi mahalliy xato (qoldiqdan oshdi / narx yo'q).
  String? _qtyError(_Row r) {
    final m = r.model;
    if (m == null || r.qtyValue <= 0) return null;
    final sameKey = _rows
        .where((o) => o.model?.modelId == m.modelId && o.filialId == r.filialId)
        .fold(0, (a, o) => a + o.qtyValue);
    final avail = _available(r);
    if (sameKey > avail) return SalesStrings.overStock(avail);
    final sameModel = _rows
        .where((o) => o.model?.modelId == m.modelId)
        .fold(0, (a, o) => a + o.qtyValue);
    if (sameModel > m.qty) return SalesStrings.overStock(m.qty);
    return null;
  }

  bool _rowValid(_Row r) {
    final m = r.model;
    final p = r.priceValue;
    return m != null &&
        m.price != null &&
        r.qtyValue > 0 &&
        _qtyError(r) == null &&
        p != null &&
        p > Decimal.zero;
  }

  bool get _itemsValid => _rows.isNotEmpty && _rows.every(_rowValid);

  bool get _hasUsd => _rows.any((r) => r.currency == Currency.usd);

  int? _amountUzs(_Row r, Decimal? rate) {
    final p = r.priceValue;
    if (p == null) return null;
    var d = p * Decimal.fromInt(r.qtyValue);
    if (r.currency == Currency.usd) {
      if (rate == null) return null;
      d = d * rate;
    }
    return d.round().toBigInt().toInt();
  }

  // ---- amallar ----

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _addClient() async {
    final c = await Navigator.of(
      context,
    ).push<Client>(MaterialPageRoute(builder: (_) => const ClientFormScreen()));
    if (c == null || !mounted) return;
    invalidateLists(ref);
    setState(() {
      _client = c;
      _step = 1;
    });
  }

  void _pickModel(_Row r, SellerStockRow? m) {
    setState(() {
      r.model = m;
      r.filialId = null;
      r.price.text = priceInput(m?.price);
      r.currency = Currency.parse(m?.currency);
    });
  }

  Future<void> _save() async {
    final body = {
      'client_id': ?_client?.id,
      'date': apiDate(_date),
      'note': _note.text.trim().isEmpty ? null : _note.text.trim(),
      'items': [
        for (final r in _rows)
          {
            'model_id': r.model!.modelId,
            'qty': r.qtyValue,
            if (r.filialId != null) 'filial_id': r.filialId,
            'price': r.priceValue.toString(),
            'currency': r.currency.api,
          },
      ],
    };
    final ok = await runSave(
      (key) => ref.read(salesRepositoryProvider).sales.create(body, key),
      validate: false,
      codeToField: const {
        'PRICE_NOT_SET': 'items',
        'INSUFFICIENT_STOCK': 'items',
        'CLIENT_NOT_FOUND': 'client_id',
      },
    );
    if (ok && mounted) {
      Navigator.of(context).pop(true);
    }
  }

  // ---- UI ----

  @override
  Widget build(BuildContext context) {
    final title = switch (_step) {
      0 => '1/3 · Mijoz (ixtiyoriy)',
      1 => SalesStrings.step2,
      _ => SalesStrings.step3,
    };
    final rate = _hasUsd ? ref.watch(usdRateProvider(apiDate(_date))) : null;
    final VoidCallback? onNext = switch (_step) {
      0 => () => setState(() => _step = 1),
      1 => _itemsValid ? () => setState(() => _step = 2) : null,
      _ => (rate != null && !rate.hasValue) ? null : _save,
    };
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(title),
          leading: BackButton(onPressed: _back),
        ),
        body: Form(
          key: formKey,
          child: switch (_step) {
            0 => _clientStep(),
            1 => _itemsStep(),
            _ => _confirmStep(rate),
          },
        ),
        bottomNavigationBar: SaveButton(
          onPressed: onNext,
          saving: saving,
          label: _step < 2 ? SalesStrings.next : AppL10n.of(context).commonSave,
        ),
      ),
    );
  }

  Widget _clientStep() {
    return Column(
      children: [
        SearchBarRow(onChanged: (v) => setState(() => _q = v)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _addClient,
              icon: const Icon(Icons.person_add_alt),
              label: const Text(SalesStrings.newClient),
            ),
          ),
        ),
        if (err('client_id') != null) _ErrorText(err('client_id')!),
        Expanded(
          child: QueryList<Client>(
            query: PagedQuery('/clients', {'q': _q}, Client.fromJson),
            empty: const EmptyState(
              text: SalesStrings.clientsEmpty,
              icon: Icons.people_outline,
            ),
            itemBuilder: (context, c) => ClientTile(
              client: c,
              selected: _client?.id == c.id,
              onTap: () => setState(() {
                if (_client?.id == c.id) {
                  _client = null;
                } else {
                  _client = c;
                  _step = 1;
                }
              }),
            ),
          ),
        ),
      ],
    );
  }

  Widget _itemsStep() {
    final stock = ref.watch(sellerStockProvider);
    return AsyncBody<List<SellerStockRow>>(
      value: stock,
      onRetry: () => ref.invalidate(sellerStockProvider),
      isEmpty: (rows) => rows.every((r) => r.qty <= 0),
      empty: const EmptyState(
        text: SalesStrings.noStock,
        icon: Icons.inventory_2_outlined,
      ),
      data: (all) {
        final models = all.where((r) => r.qty > 0).toList();
        // Ro'yxat yangilansa, tanlangan modelni yangi qatorga almashtiramiz.
        for (final r in _rows) {
          if (r.model == null) continue;
          final fresh = models.where((m) => m.modelId == r.model!.modelId);
          r.model = fresh.isEmpty ? null : fresh.first;
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Text(
              '${SalesStrings.client}: ${_client?.fullName ?? SalesStrings.noClient}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (var i = 0; i < _rows.length; i++)
              _rowCard(i, _rows[i], models),
            if (err('items') != null) _ErrorText(err('items')!),
            TextButton(
              onPressed: () => setState(() => _rows.add(_Row())),
              child: const Text(SalesStrings.addRow),
            ),
          ],
        );
      },
    );
  }

  String? _rowServerError(int i) {
    final msgs = [
      for (final e in fieldErrors.entries)
        if (e.key.startsWith('items.$i.') || e.key == 'items.$i') e.value,
    ];
    return msgs.isEmpty ? null : msgs.join('\n');
  }

  Widget _rowCard(int i, _Row r, List<SellerStockRow> models) {
    final l = AppL10n.of(context);
    final filials = ref.watch(filialNamesProvider);
    final m = r.model;
    final filialOptions = <int?>[
      null,
      if (m != null)
        for (final f in m.byFilial)
          if (f.qty > 0) f.filialId,
    ];
    final qtyErr = _qtyError(r);
    final serverErr = _rowServerError(i);
    return Card(
      key: ObjectKey(r),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppDropdown<int>(
                    label: SalesStrings.model,
                    required: true,
                    value: m?.modelId,
                    items: [for (final x in models) x.modelId],
                    itemLabel: (id) {
                      final x = models.firstWhere((e) => e.modelId == id);
                      return x.price == null
                          ? '${ref.watch(modelLabelProvider)(x.modelId, x.modelName)} — ${SalesStrings.noPrice}'
                          : '${ref.watch(modelLabelProvider)(x.modelId, x.modelName)} — ${SalesStrings.pcs(x.qty)}';
                    },
                    onChanged: (id) => _pickModel(
                      r,
                      id == null
                          ? null
                          : models.firstWhere((e) => e.modelId == id),
                    ),
                  ),
                ),
                if (_rows.length > 1)
                  IconButton(
                    tooltip: l.commonDelete,
                    icon: const Icon(Icons.close),
                    onPressed: () => setState(() {
                      _rows.removeAt(i).dispose();
                    }),
                  ),
              ],
            ),
            if (m != null && m.price == null)
              const _ErrorText(SalesStrings.noPriceCannotSell, padded: false),
            if (m != null) ...[
              AppDropdown<int?>(
                label: SalesStrings.filial,
                value: r.filialId,
                items: filialOptions,
                itemLabel: (id) {
                  if (id == null) return SalesStrings.filialAuto;
                  final q = m.byFilial
                      .where((f) => f.filialId == id)
                      .fold(0, (a, f) => a + f.qty);
                  return '${filials[id] ?? '#$id'} ($q)';
                },
                onChanged: (v) => setState(() => r.filialId = v),
              ),
              AppTextField(
                controller: r.qty,
                label: SalesStrings.qty,
                required: true,
                keyboardType: TextInputType.number,
                inputFormatters: [digitsOnly],
                helper: SalesStrings.available(_available(r)),
                errorText: qtyErr ?? serverErr,
                onChanged: (_) => setState(() {}),
              ),
              AppTextField(
                controller: r.price,
                label: SalesStrings.price,
                required: true,
                enabled: m.price != null,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [decimalInput],
                onChanged: (_) => setState(() {}),
              ),
              CurrencyToggle(
                value: r.currency,
                enabled: m.price != null,
                onChanged: (c) => setState(() => r.currency = c),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _confirmStep(AsyncValue<UsdRate>? rate) {
    final theme = Theme.of(context);
    final l = AppL10n.of(context);
    final r = rate?.value?.usdUzs;
    final amounts = [for (final row in _rows) _amountUzs(row, r)];
    final total = amounts.every((a) => a != null)
        ? amounts.fold<int>(0, (a, b) => a + b!)
        : null;
    final formErrors = fieldErrors.entries
        .where((e) => !const {'date', 'note'}.contains(e.key))
        .map((e) => e.value)
        .toSet()
        .toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          '${SalesStrings.client}: ${_client?.fullName ?? SalesStrings.noClient}',
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        for (var i = 0; i < _rows.length; i++)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              _rows[i].model == null
                  ? ''
                  : ref.watch(modelLabelProvider)(
                      _rows[i].model!.modelId,
                      _rows[i].model!.modelName,
                    ),
            ),
            subtitle: Text(
              '${SalesStrings.pcs(_rows[i].qtyValue)} × '
              '${formatMoney(_rows[i].priceValue ?? Decimal.zero, _rows[i].currency.api)}',
            ),
            trailing: Text(
              amounts[i] == null ? '…' : formatSum(amounts[i]!),
              style: theme.textTheme.titleSmall,
            ),
          ),
        const Divider(),
        if (rate != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: switch (rate) {
              AsyncValue(:final value?) => Text(
                SalesStrings.rateLine(
                  groupDigits(value.usdUzs.round().toBigInt().toInt()),
                  formatDate(parseApiDate(value.rateDate) ?? _date),
                ),
                style: theme.textTheme.bodyMedium,
              ),
              AsyncValue(hasError: true) => Row(
                children: [
                  const Expanded(
                    child: _ErrorText(SalesStrings.rateError, padded: false),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.invalidate(usdRateProvider(apiDate(_date))),
                    child: Text(l.commonRetry),
                  ),
                ],
              ),
              _ => const Text(SalesStrings.rateLoading),
            },
          ),
        Row(
          children: [
            Expanded(
              child: Text(
                SalesStrings.total,
                style: theme.textTheme.titleLarge,
              ),
            ),
            Text(
              total == null ? '…' : formatSum(total),
              style: theme.textTheme.titleLarge,
            ),
          ],
        ),
        const SizedBox(height: 16),
        DateField(
          label: l.commonDate,
          value: _date,
          serverError: err('date'),
          onChanged: (d) => setState(() => _date = d),
        ),
        AppTextField(
          controller: _note,
          label: SalesStrings.note,
          maxLines: 2,
          serverError: err('note'),
        ),
        for (final e in formErrors) _ErrorText(e, padded: false),
      ],
    );
  }
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.text, {this.padded = true});

  final String text;
  final bool padded;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padded
          ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
          : const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    );
  }
}
