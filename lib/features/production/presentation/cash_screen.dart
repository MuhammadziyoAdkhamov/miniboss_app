import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/ios_kit.dart';
import '../../../core/widgets/save_button.dart';
import '../../../data/repositories.dart';
import '../../raw_materials/data/raw_materials_repository.dart';
import '../../sales/presentation/sale_widgets.dart';
import '../../../routing/app_shell.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../data/production_repository.dart';
import '../domain/production.dart';
import '../../../core/widgets/app_segmented.dart';

final cashProvider = FutureProvider.autoDispose<Cash>(
  (ref) => ref.watch(productionRepositoryProvider).cash(),
);

final exchangesProvider = FutureProvider.autoDispose<List<Exchange>>(
  (ref) => ref.watch(productionRepositoryProvider).exchanges(),
);

String _uzs(double v) => formatSum(v.round());

String _usd(double v) => formatUsd(v.toStringAsFixed(2));

/// Kassa: dollar va so'm alohida, ayirboshlashlar.
class CashScreen extends ConsumerWidget {
  const CashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(cashProvider);
    final readOnly = ref.watch(readOnlyProvider(AppSection.cash));
    Future<void> refresh() async {
      ref.invalidate(cashProvider);
      ref.invalidate(exchangesProvider);
      await ref.read(cashProvider.future);
    }

    return SectionScaffold(
      section: AppSection.cash,
      title: 'Kassa',
      showFilialPicker: false,
      fab: readOnly
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(CupertinoIcons.arrow_2_squarepath),
              label: const Text('Ayirboshlash'),
              onPressed: () async {
                if (await _showExchangeSheet(context)) await refresh();
              },
            ),
      body: RefreshIndicator(
        onRefresh: refresh,
        child: AsyncBody<Cash>(
          value: value,
          onRetry: refresh,
          data: (c) => ListView(
            // Pastki tugma oxirgi qatorni yopmasin.
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
            children: [
              _Balance(
                label: "So'm",
                value: _uzs(c.balanceUzs),
                color: AppColors.deepBlue,
              ),
              const SizedBox(height: AppSpace.md),
              _Balance(
                label: 'Dollar',
                value: _usd(c.balanceUsd),
                color: AppColors.deepGreen,
              ),
              const SizedBox(height: AppSpace.xl),
              _SideCard(
                title: "So'm",
                currency: 'UZS',
                side: c.uzs,
                fmt: _uzs,
              ),
              _SideCard(
                title: 'Dollar',
                currency: 'USD',
                side: c.usd,
                fmt: _usd,
              ),
              const _Exchanges(),
            ],
          ),
        ),
      ),
    );
  }
}

class _Balance extends StatelessWidget {
  const _Balance({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(AppSpace.lg),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(AppRadius.md),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          '$label qoldig\'i',
          style: const TextStyle(color: Colors.white, fontSize: AppFont.body),
        ),
        const SizedBox(height: AppSpace.xs),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            maxLines: 1,
            style: const TextStyle(
              color: Colors.white,
              fontSize: AppFont.headlineLarge,
              fontWeight: FontWeight.w800,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    ),
  );
}

class _SideCard extends StatelessWidget {
  const _SideCard({
    required this.title,
    required this.currency,
    required this.side,
    required this.fmt,
  });

  final String title;

  /// `UZS` yoki `USD`: tafsilotda faqat shu valyutadagi yozuvlar.
  final String currency;
  final CashSide side;
  final String Function(double) fmt;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final rows = <(String, double, _Detail?)>[
      ('Sotuvdan tushum', side.salesIn, _Detail.sales),
      ('Ayirboshlashdan kirdi', side.exchangeIn, null),
      ('Xomashyo', -side.rawOut, _Detail.raw),
      ('Xarajatlar', -side.expenseOut, _Detail.expenses),
      // Oylik va avans faqat so'mda beriladi.
      ('Ish haqi', -side.wagesOut, currency == 'UZS' ? _Detail.wages : null),
      ('Ayirboshlashga chiqdi', -side.exchangeOut, null),
    ].where((r) => r.$2 != 0).toList();
    String signed(double v) =>
        '${v > 0 ? '+' : (v < 0 ? '−' : '')}${fmt(v.abs())}';
    Color? tone(double v) =>
        v == 0 ? null : context.inkOf(v > 0 ? p.success : p.danger);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.lg),
      child: SectionCard(
        title: title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (rows.isEmpty)
              Text(
                'Harakat yo\'q',
                style: TextStyle(fontSize: AppFont.body, color: p.muted),
              ),
            for (final r in rows)
              ValueLine(
                r.$1,
                signed(r.$2),
                color: tone(r.$2),
                onTap: r.$3 == null
                    ? null
                    : () => _showDetail(context, r.$3!, currency),
              ),
            if (rows.isNotEmpty) ...[
              const Divider(height: AppSpace.lg),
              ValueLine(
                'Kirim − chiqim',
                signed(side.net),
                color: tone(side.net),
                strong: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

enum _Detail {
  sales('Sotuvdan tushum'),
  raw('Xomashyo'),
  expenses('Xarajatlar'),
  wages('Ish haqi');

  const _Detail(this.title);

  final String title;
}

/// Kassa qatori tafsiloti: nimaga, kimga, qancha (o'z valyutasida).
class _DetailRow {
  const _DetailRow(
    this.title,
    this.subtitle,
    this.amount,
    this.date, {
    this.saleId,
  });

  /// Sotuv bo'lsa — bosilganda sotuv tafsiloti ochiladi.
  final int? saleId;
  final String title;
  final String subtitle;
  final String amount;
  final String date;
}

final _detailProvider = FutureProvider.autoDispose
    .family<List<_DetailRow>, (_Detail, String)>((ref, arg) async {
      const q = {'page': 1, 'limit': 200};
      String day(String d) => formatDate(parseApiDate(d) ?? today());
      final out = <_DetailRow>[];
      switch (arg.$1) {
        case _Detail.sales:
          final page = await ref.watch(salesRepositoryProvider).sales.list(q);
          for (final sale in page.items) {
            if (sale.isCancelled) continue;
            final items = [
              for (final i in sale.items)
                if (i.currency.toUpperCase() == arg.$2) i,
            ];
            if (items.isEmpty) continue;
            final sum = items.fold(
              Decimal.zero,
              (a, i) => a + Decimal.parse(i.price) * Decimal.fromInt(i.qty),
            );
            final qty = items.fold(0, (a, i) => a + i.qty);
            out.add(
              _DetailRow(
                sale.clientName ?? 'Mijozsiz',
                '${day(sale.date)} · $qty dona',
                formatMoney(sum, arg.$2),
                sale.date,
                saleId: sale.id,
              ),
            );
          }
        case _Detail.raw:
          final page = await ref
              .watch(rawMaterialsRepositoryProvider)
              .list(limit: 200);
          for (final m in page.items) {
            if (m.currency.toUpperCase() != arg.$2) continue;
            final sum =
                Decimal.parse(m.pricePerKg) * Decimal.parse(m.weightKg);
            out.add(
              _DetailRow(
                [m.name, ?m.color].join(', '),
                '${day(m.date)} · ${formatKg(m.weightKg)} × '
                    '${formatMoney(m.pricePerKg, m.currency)}',
                formatMoney(sum, m.currency),
                m.date,
              ),
            );
          }
        case _Detail.expenses:
          final page = await ref.watch(expensesRepositoryProvider).list(q);
          for (final e in page.items) {
            if (e.currency.toUpperCase() != arg.$2) continue;
            out.add(
              _DetailRow(
                e.name,
                [day(e.date), ?e.note].join(' · '),
                formatMoney(e.amount, e.currency),
                e.date,
              ),
            );
          }
        case _Detail.wages:
          final repo = ref.watch(payrollRepositoryProvider);
          final advancesF = repo.advances.list(q);
          final payments = (await repo.payments.list(q)).items;
          final advances = (await advancesF).items;
          for (final x in payments) {
            out.add(
              _DetailRow(
                x.workerName ?? 'Hodim',
                ['Oylik', day(x.date), ?x.note].join(' · '),
                formatSum(x.amountUzs),
                x.date,
              ),
            );
          }
          for (final x in advances) {
            out.add(
              _DetailRow(
                x.workerName ?? 'Hodim',
                ['Avans', day(x.date), ?x.note].join(' · '),
                formatSum(x.amountUzs),
                x.date,
              ),
            );
          }
      }
      out.sort((a, b) => b.date.compareTo(a.date));
      return out;
    });

Future<void> _showDetail(BuildContext context, _Detail kind, String currency) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => FractionallySizedBox(
        heightFactor: 0.85,
        child: _DetailSheet(kind: kind, currency: currency),
      ),
    );

class _DetailSheet extends ConsumerWidget {
  const _DetailSheet({required this.kind, required this.currency});

  final _Detail kind;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(_detailProvider((kind, currency)));
    final title = '${kind.title} · ${currency == 'USD' ? r'$' : "so'm"}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            title,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
          ),
        ),
        Expanded(
          child: AsyncBody<List<_DetailRow>>(
            value: value,
            onRetry: () => ref.invalidate(_detailProvider((kind, currency))),
            data: (rows) => rows.isEmpty
                ? const Center(child: Text("Yozuv yo'q"))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    itemCount: rows.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, i) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      onTap: rows[i].saleId == null
                          ? null
                          : () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    SaleDetailScreen(saleId: rows[i].saleId!),
                              ),
                            ),
                      title: Text(
                        rows[i].title,
                        style: const TextStyle(fontSize: AppFont.bodyLarge),
                      ),
                      subtitle: Text(rows[i].subtitle),
                      trailing: Text(
                        rows[i].amount,
                        style: const TextStyle(
                          fontSize: AppFont.bodyLarge,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _Exchanges extends ConsumerWidget {
  const _Exchanges();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(exchangesProvider).value ?? const [];
    final readOnly = ref.watch(readOnlyProvider(AppSection.cash));
    if (list.isEmpty) return const SizedBox.shrink();
    return GroupSection(
      title: 'Ayirboshlashlar',
      children: [
        for (final x in list)
          RecordTile(
            title: x.toUzs ? "Dollardan so'mga" : "So'mdan dollarga",
            subtitle:
                '${formatDate(parseApiDate(x.date) ?? today())} · '
                '1 \$ = ${formatDecimal(x.rate)} so\'m',
            lines: [
              ValueLine('Berildi', x.toUzs ? _usd(x.usd) : formatSum(x.uzs)),
              ValueLine('Olindi', x.toUzs ? formatSum(x.uzs) : _usd(x.usd)),
            ],
            onLongPress: readOnly
                ? null
                : () async {
                    if (!await confirmDelete(
                      context,
                      '${_usd(x.usd)} ayirboshlash',
                    )) {
                      return;
                    }
                    try {
                      await ref
                          .read(productionRepositoryProvider)
                          .deleteExchange(x.id);
                      ref.invalidate(cashProvider);
                      ref.invalidate(exchangesProvider);
                      if (context.mounted) showSnack(context, "O'chirildi");
                    } catch (e) {
                      if (context.mounted) showFailure(context, e);
                    }
                  },
          ),
      ],
    );
  }
}

Future<bool> _showExchangeSheet(BuildContext context) async {
  final ok = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: const _ExchangeSheet(),
    ),
  );
  return ok ?? false;
}

class _ExchangeSheet extends ConsumerStatefulWidget {
  const _ExchangeSheet();

  @override
  ConsumerState<_ExchangeSheet> createState() => _ExchangeSheetState();
}

class _ExchangeSheetState extends ConsumerState<_ExchangeSheet>
    with SaveFormMixin {
  bool _toUzs = true;
  final _usd = TextEditingController();
  final _rate = TextEditingController();
  final _note = TextEditingController();
  DateTime _date = today();

  @override
  void dispose() {
    _usd.dispose();
    _rate.dispose();
    _note.dispose();
    super.dispose();
  }

  double? _num(String s) =>
      double.tryParse(s.replaceAll(' ', '').replaceAll(',', '.'));

  Future<void> _save() async {
    final ok = await runSave(
      (key) => ref
          .read(productionRepositoryProvider)
          .addExchange(
            toUzs: _toUzs,
            usd: '${_num(_usd.text)}',
            rate: '${_num(_rate.text)}',
            date: _date,
            note: _note.text.trim().isEmpty ? null : _note.text.trim(),
            key: key,
          ),
    );
    if (!ok || !mounted) return;
    showSnack(context, 'Saqlandi');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final usd = _num(_usd.text) ?? 0;
    final rate = _num(_rate.text) ?? 0;
    String? need(String? v) => (_num(v ?? '') ?? 0) <= 0 ? 'Kiriting' : null;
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
                const Text(
                  'Valyuta ayirboshlash',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: AppSegmented<bool>(
                    groupValue: _toUzs,
                    children: const {
                      true: Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          "\$ → so'm",
                          style: TextStyle(fontSize: 17),
                        ),
                      ),
                      false: Padding(
                        padding: EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          "so'm → \$",
                          style: TextStyle(fontSize: 17),
                        ),
                      ),
                    },
                    onValueChanged: (v) => setState(() => _toUzs = v ?? true),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _usd,
                  label: 'Dollar miqdori',
                  required: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: need,
                  serverError: err('usd_amount'),
                ),
                AppTextField(
                  controller: _rate,
                  label: 'Kurs (1 \$ = so\'m)',
                  required: true,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: need,
                  serverError: err('rate'),
                ),
                if (usd > 0 && rate > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      '= ${formatSum((usd * rate).round())}',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                DateField(
                  label: 'Sana',
                  value: _date,
                  onChanged: (d) => setState(() => _date = d),
                ),
                AppTextField(controller: _note, label: 'Izoh'),
              ],
            ),
          ),
          SaveButton(onPressed: _save, saving: saving),
        ],
      ),
    );
  }
}
