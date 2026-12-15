import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../models/presentation/models_screen.dart';
import '../domain/sale.dart';
import '../sales_providers.dart';
import '../sales_strings.dart';

/// "Zaxiram" (TZ 6.9): 3 filialdagi mahsulot, narx. Bosilsa — narx qo'yish.
class SellerStockScreen extends ConsumerWidget {
  const SellerStockScreen({super.key});

  Future<void> _setPrice(
    BuildContext context,
    WidgetRef ref,
    SellerStockRow row,
  ) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => SellerPriceScreen(row: row)),
    );
    if (saved == true) ref.invalidate(sellerStockProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final value = ref.watch(sellerStockProvider);
    final readOnly = ref.watch(readOnlyProvider(AppSection.sellerStock));
    final filials = ref.watch(filialNamesProvider);
    Future<void> refresh() => ref.refresh(sellerStockProvider.future);
    return SectionScaffold(
      section: AppSection.sellerStock,
      title: l.sectionSellerStock,
      showFilialPicker: false,
      body: AsyncBody<List<SellerStockRow>>(
        value: value,
        onRetry: refresh,
        isEmpty: (rows) => rows.isEmpty,
        empty: RefreshIndicator(
          onRefresh: refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(
                height: 360,
                child: EmptyState(
                  text: SalesStrings.stockEmpty,
                  icon: Icons.inventory_2_outlined,
                ),
              ),
            ],
          ),
        ),
        data: (rows) => RefreshIndicator(
          onRefresh: refresh,
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 32),
            itemCount: rows.length,
            separatorBuilder: (_, _) => const Divider(height: 1, indent: 84),
            itemBuilder: (context, i) => _StockTile(
              row: rows[i],
              filials: filials,
              onTap: readOnly ? null : () => _setPrice(context, ref, rows[i]),
            ),
          ),
        ),
      ),
    );
  }
}

class _StockTile extends StatelessWidget {
  const _StockTile({required this.row, required this.filials, this.onTap});

  final SellerStockRow row;
  final Map<int, String> filials;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final r = row;
    final byFilial = [
      for (final f in r.byFilial)
        if (f.qty != 0) '${filials[f.filialId] ?? '#${f.filialId}'}: ${f.qty}',
    ].join(' · ');
    return ListTile(
      minTileHeight: 72,
      onTap: onTap,
      leading: ModelThumb(url: r.thumbUrl),
      title: Text(r.modelName),
      subtitle: byFilial.isEmpty ? null : Text(byFilial),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(SalesStrings.pcs(r.qty), style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          if (r.price != null)
            Text(formatMoney(r.price!, r.currency ?? 'UZS'))
          else
            const NoPriceBadge(),
        ],
      ),
    );
  }
}

/// "Narx qo'yilmagan" belgisi.
class NoPriceBadge extends StatelessWidget {
  const NoPriceBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        SalesStrings.noPrice,
        style: TextStyle(color: scheme.onErrorContainer, fontSize: 12),
      ),
    );
  }
}

/// Narxni ko'rsatish uchun matn: "125000.00" → "125000".
String priceInput(String? price) {
  if (price == null) return '';
  final d = Decimal.tryParse(price);
  return d == null ? price : d.toString();
}

/// Narx qo'yish: Narx* va Valyuta* (`PUT /seller/prices/{model_id}`).
class SellerPriceScreen extends ConsumerStatefulWidget {
  const SellerPriceScreen({super.key, required this.row});

  final SellerStockRow row;

  @override
  ConsumerState<SellerPriceScreen> createState() => _SellerPriceScreenState();
}

class _SellerPriceScreenState extends ConsumerState<SellerPriceScreen>
    with SaveFormMixin {
  late final _price = TextEditingController(
    text: priceInput(widget.row.price),
  );
  late Currency _currency = Currency.parse(widget.row.currency);

  @override
  void dispose() {
    _price.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final price = parseDecimal(_price.text)!;
    final ok = await runSave(
      (_) => ref
          .read(salesRepositoryProvider)
          .setPrice(widget.row.modelId, price.toString(), _currency.api),
    );
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    return FormPage(
      title: widget.row.modelName,
      formKey: formKey,
      saving: saving,
      onSave: _save,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(
            children: [
              ModelThumb(url: widget.row.thumbUrl, size: 64),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  SalesStrings.available(widget.row.qty),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ],
          ),
        ),
        AppTextField(
          controller: _price,
          label: SalesStrings.price,
          required: true,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [decimalInput],
          serverError: err('price'),
          validator: (v) {
            final d = parseDecimal(v ?? '');
            return d == null || d <= Decimal.zero ? l.commonRequired : null;
          },
        ),
        Text(req(SalesStrings.currency)),
        const SizedBox(height: 6),
        CurrencyToggle(
          value: _currency,
          onChanged: (c) => setState(() => _currency = c),
        ),
        if (err('currency') != null)
          Text(
            err('currency')!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}
