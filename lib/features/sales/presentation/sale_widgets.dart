import 'package:decimal/decimal.dart';

import '../../models/model_label.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart';
import '../../../theme/tokens.dart';
import '../../../routing/menu.dart';
import '../../../core/widgets/ios_kit.dart';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/shared/shared_docs.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/paged_list.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../data/repositories.dart';
import '../domain/sale.dart';
import '../sales_providers.dart';
import '../sales_strings.dart';
import 'sale_colors.dart';
import 'stock_colors.dart';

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
      s.clientName ?? SalesStrings.noClient,
      saleTotalText(s),
    ),
    confirmLabel: 'Ha, bekor qilish',
    destructive: true,
  );
  if (!ok || !context.mounted) return false;
  final done = await runAction(
    context,
    () => ref.read(salesRepositoryProvider).cancel(s.id),
    success: SalesStrings.saleCancelDone,
  );
  if (done) {
    // Sotilgan ranglar omborga qaytadi (DEMO: /shared/stock_colors).
    final tags = ColorSaleTag.parse(s.note);
    if (tags.isNotEmpty) {
      final errors = await applyColorTags(
        ref.read(sharedDocsProvider),
        tags,
        1,
      );
      ref.invalidate(stockColorsProvider);
      if (errors.isNotEmpty && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Sotuv bekor qilindi, lekin ranglar qoldig'i qaytmadi. "
              'Omborda ranglarni tekshiring.',
            ),
          ),
        );
      }
    }
    invalidateLists(ref);
    invalidateAfterSale(ref);
    ref.invalidate(saleDetailProvider(s.id));
  }
  return done;
}

/// Bekor qilingan sotuvni o'chirish (tasdiq bilan). Muvaffaqiyatda `true`.
Future<bool> deleteSale(BuildContext context, WidgetRef ref, Sale s) async {
  final ok = await confirmDelete(
    context,
    '${s.clientName ?? SalesStrings.noClient} — ${saleTotalText(s)} sotuvi',
  );
  if (!ok || !context.mounted) return false;
  final done = await runAction(
    context,
    () => ref.read(salesRepositoryProvider).sales.delete(s.id),
    success: "O'chirildi",
  );
  if (done) invalidateLists(ref);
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
      // Har bir sotuv alohida karta: bir-biridan ajralib turadi.
      separated: false,
      itemBuilder: (context, s) => _SaleCard(
        child: SaleTile(
        sale: s,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                SaleDetailScreen(saleId: s.id, canCancel: canCancel),
          ),
        ),
        onLongPress: !canCancel
            ? null
            : () => showActionsSheet(
                context,
                title: s.clientName ?? SalesStrings.noClient,
                actions: [
                  // Bekor qilingan sotuv faqat o'chiriladi; faoli — avval
                  // bekor qilinadi.
                  s.isCancelled
                      ? LongPressAction(
                          label: "O'chirish",
                          icon: Icons.delete_outline,
                          destructive: true,
                          onTap: () => deleteSale(context, ref, s),
                        )
                      : LongPressAction(
                          label: SalesStrings.saleCancel,
                          icon: Icons.undo,
                          destructive: true,
                          onTap: () => cancelSale(context, ref, s),
                        ),
                ],
              ),
        ),
      ),
    );
  }
}

class _SaleCard extends StatelessWidget {
  const _SaleCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 0, 16, AppSpace.md),
    child: Material(
      color: context.appPalette.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: child,
    ),
  );
}

class SaleTile extends StatelessWidget {
  const SaleTile({super.key, required this.sale, this.onTap, this.onLongPress});

  final Sale sale;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final s = sale;
    return RecordTile(
      leading: IconBadge(
        icon: CupertinoIcons.bag_fill,
        size: 38,
        color: s.isCancelled
            ? kSkippedStageColor
            : sectionColor(AppSection.sales),
      ),
      title: s.clientName ?? SalesStrings.noClient,
      subtitle: [
        _date(s.date),
        if (s.totalQty > 0) SalesStrings.pcs(s.totalQty),
      ].join(' · '),
      badge: s.isCancelled ? const _CancelledPill() : null,
      muted: s.isCancelled,
      lines: _sums(context, s),
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

class _CancelledPill extends StatelessWidget {
  const _CancelledPill();

  @override
  Widget build(BuildContext context) =>
      Pill(SalesStrings.saleCancelled, color: context.appPalette.danger);
}

/// Sotuv jami o'z valyutasida, o'girilmaydi: "50 000 so'm", "\$6,00" yoki
/// ikkalasi bo'lsa "50 000 so'm + \$6,00". Mahsulotlar kelmagan bo'lsa —
/// serverning so'mdagi jami.
String saleTotalText(Sale s) {
  if (s.items.isEmpty) return formatSum(s.totalUzs);
  final by = <String, Decimal>{};
  for (final i in s.items) {
    final c = i.currency.toUpperCase();
    by[c] =
        (by[c] ?? Decimal.zero) +
        Decimal.parse(i.price) * Decimal.fromInt(i.qty);
  }
  return [
    for (final c in [
      'UZS',
      'USD',
      ...by.keys.where((k) => k != 'UZS' && k != 'USD'),
    ])
      if (by[c] != null) formatMoney(by[c]!, c),
  ].join(' + ');
}

/// Jami va (Boshliqqa) tannarx, foyda. Bekor qilingan sotuvda kulrang.
List<Widget> _sums(BuildContext context, Sale s) {
  final p = context.appPalette;
  final off = s.isCancelled ? p.muted : null;
  return [
    ValueLine(SalesStrings.total, saleTotalText(s), strong: true, color: off),
    if (s.costUzs != null)
      ValueLine(SalesStrings.cost, formatSum(s.costUzs!), color: off),
    if (s.profitUzs != null)
      ValueLine(
        s.profitUzs! < 0 ? SalesStrings.loss : SalesStrings.profit,
        formatSum(s.profitUzs!.abs()),
        color: off ?? context.inkOf(s.profitUzs! < 0 ? p.danger : p.success),
      ),
  ];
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
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      s.clientName ?? SalesStrings.noClient,
                      style: theme.textTheme.titleLarge,
                    ),
                    if (s.isCancelled)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSpace.sm),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: _CancelledPill(),
                        ),
                      ),
                    ValueLine('Sana', _date(s.date)),
                    if (ColorSaleTag.stripTags(s.note).isNotEmpty)
                      Text(
                        '${SalesStrings.note}: ${ColorSaleTag.stripTags(s.note)}',
                        style: TextStyle(
                          fontSize: AppFont.body,
                          color: context.appPalette.muted,
                        ),
                      ),
                    const Divider(height: AppSpace.xl),
                    ..._sums(context, s),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.xl),
              GroupSection(
                title: SalesStrings.items,
                children: [
                  for (final i in s.items)
                    RecordTile(
                      title: ref.watch(modelLabelProvider)(
                        i.modelId,
                        i.modelName ?? '#${i.modelId}',
                      ),
                      subtitle: _withColors(
                        _itemNote(i, filials),
                        ColorSaleTag.parse(s.note).where(
                          (t) =>
                              t.modelId == i.modelId &&
                              t.filialId == i.filialId,
                        ),
                      ),
                      lines: [
                        ValueLine(
                          unbroken(
                            '${SalesStrings.pcs(i.qty)} × '
                            '${formatMoney(i.price, i.currency)}',
                          ),
                          formatMoney(
                            Decimal.parse(i.price) * Decimal.fromInt(i.qty),
                            i.currency,
                          ),
                        ),
                        if (i.profitUzs != null)
                          ValueLine(
                            i.profitUzs! < 0
                                ? SalesStrings.loss
                                : SalesStrings.profit,
                            formatSum(i.profitUzs!.abs()),
                            color: context.inkOf(
                              i.profitUzs! < 0
                                  ? context.appPalette.danger
                                  : context.appPalette.success,
                            ),
                          ),
                      ],
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// "1-filial · Kurs: 12 650 so'm"; aytadigan gap bo'lmasa `null`.
  String? _itemNote(SaleItem i, Map<int, String> filials) {
    final text = [
      if (filials[i.filialId] != null) filials[i.filialId]!,
      if (i.currency.toUpperCase() == 'USD' && i.rate != null)
        '${SalesStrings.rate}: ${formatMoney(i.rate!, 'UZS')}',
    ].join(' · ');
    return text.isEmpty ? null : text;
  }
}

/// Boshliq yoki sotuvchi bekor qila oladimi (faqat o'qish rejimida emas).
bool canCancelSales(WidgetRef ref) =>
    !ref.watch(readOnlyProvider(AppSection.sales));

/// Qator izohiga ranglarni qo'shish: "Qizil — 10, Oq — 15".
String? _withColors(String? base, Iterable<ColorSaleTag> tags) {
  final colors = [
    for (final t in tags)
      for (final e in t.colors.entries) '${colorLabel(e.key)} — ${e.value}',
  ];
  if (colors.isEmpty) return base;
  final line = 'Ranglar: ${colors.join(', ')}';
  return base == null || base.isEmpty ? line : '$base\n$line';
}
