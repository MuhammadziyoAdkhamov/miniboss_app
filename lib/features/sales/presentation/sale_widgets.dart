import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/paged_list.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../data/repositories.dart';
import '../domain/sale.dart';
import '../sales_providers.dart';
import '../sales_strings.dart';

String _date(String s) {
  final d = parseApiDate(s);
  return d == null ? s : formatDate(d);
}

/// Sotuvni bekor qilish (tasdiq bilan). Muvaffaqiyatda `true`.
Future<bool> cancelSale(BuildContext context, WidgetRef ref, Sale s) async {
  final ok = await confirmAction(
    context,
    title: SalesStrings.saleCancelTitle,
    body: SalesStrings.saleCancelBody(
      s.clientName ?? '#${s.clientId}',
      formatSum(s.totalUzs),
    ),
    confirmLabel: SalesStrings.saleCancel,
    destructive: true,
  );
  if (!ok || !context.mounted) return false;
  final done = await runAction(
    context,
    () => ref.read(salesRepositoryProvider).cancel(s.id),
    success: SalesStrings.saleCancelDone,
  );
  if (done) {
    invalidateLists(ref);
    invalidateStocks(ref);
    ref.invalidate(saleDetailProvider(s.id));
  }
  return done;
}

/// Sotuvlar ro'yxati (sahifali). [params] — `client_id`, `filial_id` va h.k.
class SalesList extends ConsumerWidget {
  const SalesList({
    super.key,
    required this.params,
    required this.empty,
    required this.canCancel,
    this.header,
  });

  final Map<String, dynamic> params;
  final Widget empty;
  final bool canCancel;
  final Widget? header;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return QueryList<Sale>(
      query: PagedQuery('/sales', params, Sale.fromJson),
      empty: empty,
      header: header,
      itemBuilder: (context, s) => SaleTile(
        sale: s,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => SaleDetailScreen(saleId: s.id, canCancel: canCancel),
          ),
        ),
        onLongPress: !canCancel || s.isCancelled
            ? null
            : () => showActionsSheet(
                context,
                title: s.clientName,
                actions: [
                  LongPressAction(
                    label: SalesStrings.saleCancel,
                    icon: Icons.undo,
                    destructive: true,
                    onTap: () => cancelSale(context, ref, s),
                  ),
                ],
              ),
      ),
    );
  }
}

class SaleTile extends StatelessWidget {
  const SaleTile({super.key, required this.sale, this.onTap, this.onLongPress});

  final Sale sale;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = sale;
    final muted = s.isCancelled ? theme.colorScheme.outline : null;
    final sub = [
      _date(s.date),
      if (s.totalQty > 0) SalesStrings.pcs(s.totalQty),
      if (s.isCancelled) SalesStrings.saleCancelled,
    ].join(' · ');
    return ListTile(
      minTileHeight: 64,
      onTap: onTap,
      onLongPress: onLongPress,
      title: Text(
        s.clientName ?? '#${s.clientId}',
        style: TextStyle(color: muted),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(sub),
          if (s.profitUzs != null || s.costUzs != null)
            Text(
              [
                if (s.costUzs != null)
                  '${SalesStrings.cost}: ${formatSum(s.costUzs!)}',
                if (s.profitUzs != null)
                  '${SalesStrings.profit}: ${formatSum(s.profitUzs!)}',
              ].join(' · '),
              style: TextStyle(
                color: (s.profitUzs ?? 0) < 0 ? theme.colorScheme.error : null,
              ),
            ),
        ],
      ),
      trailing: Text(
        formatSum(s.totalUzs),
        style: theme.textTheme.titleMedium?.copyWith(
          color: muted,
          decoration: s.isCancelled ? TextDecoration.lineThrough : null,
        ),
      ),
    );
  }
}

/// Sotuv tafsiloti: mahsulotlar, jami, (Boshliqqa) tannarx va foyda.
class SaleDetailScreen extends ConsumerWidget {
  const SaleDetailScreen({
    super.key,
    required this.saleId,
    this.canCancel = false,
  });

  final int saleId;
  final bool canCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(saleDetailProvider(saleId));
    final filials = ref.watch(filialNamesProvider);
    final theme = Theme.of(context);
    final sale = value.value;
    return Scaffold(
      appBar: AppBar(
        title: const Text(SalesStrings.saleDetail),
        actions: [
          if (canCancel && sale != null && !sale.isCancelled)
            TextButton(
              onPressed: () async {
                final done = await cancelSale(context, ref, sale);
                if (done && context.mounted) Navigator.of(context).pop();
              },
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
              ),
              child: const Text(SalesStrings.saleCancel),
            ),
        ],
      ),
      body: AsyncBody<Sale>(
        value: value,
        onRetry: () => ref.invalidate(saleDetailProvider(saleId)),
        data: (s) => RefreshIndicator(
          onRefresh: () => ref.refresh(saleDetailProvider(saleId).future),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 32),
            children: [
              ListTile(
                title: Text(
                  s.clientName ?? '#${s.clientId}',
                  style: theme.textTheme.titleLarge,
                ),
                subtitle: Text(
                  [
                    _date(s.date),
                    if (s.isCancelled) SalesStrings.saleCancelled,
                    if ((s.note ?? '').isNotEmpty) s.note!,
                  ].join(' · '),
                ),
              ),
              const Divider(height: 1),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  SalesStrings.items,
                  style: theme.textTheme.titleSmall,
                ),
              ),
              for (final i in s.items)
                ListTile(
                  title: Text(i.modelName ?? '#${i.modelId}'),
                  subtitle: Text(
                    [
                      '${SalesStrings.pcs(i.qty)} × ${formatMoney(i.price, i.currency)}',
                      if (filials[i.filialId] != null) filials[i.filialId]!,
                      if (i.currency.toUpperCase() == 'USD' && i.rate != null)
                        '${SalesStrings.rate}: ${formatMoney(i.rate!, 'UZS')}',
                      if (i.profitUzs != null)
                        '${SalesStrings.profit}: ${formatSum(i.profitUzs!)}',
                    ].join(' · '),
                  ),
                  trailing: Text(formatSum(i.amountUzs)),
                ),
              const Divider(height: 1),
              _SumRow(label: SalesStrings.total, value: s.totalUzs, bold: true),
              if (s.costUzs != null)
                _SumRow(label: SalesStrings.cost, value: s.costUzs!),
              if (s.profitUzs != null)
                _SumRow(label: SalesStrings.profit, value: s.profitUzs!),
            ],
          ),
        ),
      ),
    );
  }
}

class _SumRow extends StatelessWidget {
  const _SumRow({required this.label, required this.value, this.bold = false});

  final String label;
  final int value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = bold ? theme.textTheme.titleMedium : theme.textTheme.bodyLarge;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(
            formatSum(value),
            style: style?.copyWith(
              color: value < 0 ? theme.colorScheme.error : null,
            ),
          ),
        ],
      ),
    );
  }
}

/// Boshliq yoki sotuvchi bekor qila oladimi (faqat o'qish rejimida emas).
bool canCancelSales(WidgetRef ref) => !ref.watch(readOnlyProvider(AppSection.sales));
