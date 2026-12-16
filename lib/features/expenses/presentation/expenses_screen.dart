import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/filial_field.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/ios_kit.dart';
import '../../../core/widgets/paged_list.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../core/widgets/date_range.dart';
import '../../../core/widgets/search_row.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../reference/reference_data.dart';
import '../domain/expense.dart';
import '../domain/expense_meta.dart';
import '../expenses_strings.dart';

/// Ro'yxat qatori: xarajat va tiklangan turi/kategoriyasi.
class _Row {
  const _Row(this.expense, this.meta);

  final Expense expense;
  final ExpenseMeta meta;
}

/// Oy sarlavhasi (ro'yxat ichida): jami va turlar bo'yicha qismlari.
class _MonthHeader {
  const _MonthHeader(this.month, this.total, this.market, this.other);

  final DateTime month;

  /// Jami o'z valyutalarida ("55 000 so'm + \$12,00"), o'girilmaydi.
  /// `null` — hamma yozuv hali yuklanmagan, jami noma'lum.
  final String? total;
  final String market;
  final String other;
}

/// Valyuta bo'yicha yig'indi.
typedef _Sums = Map<String, Decimal>;

void _add(_Sums into, Expense e) {
  final c = e.currency.toUpperCase();
  into[c] = (into[c] ?? Decimal.zero) + Decimal.parse(e.amount);
}

/// "55 000 so'm + \$12,00"; bo'sh bo'lsa "0 so'm".
String _sumsText(Iterable<_Sums> parts) {
  final all = <String, Decimal>{};
  for (final p in parts) {
    p.forEach((c, v) => all[c] = (all[c] ?? Decimal.zero) + v);
  }
  if (all.isEmpty) return formatSum(0);
  final keys = [
    if (all.containsKey('UZS')) 'UZS',
    ...all.keys.where((k) => k != 'UZS'),
  ];
  return [for (final c in keys) formatMoney(all[c]!, c)].join(' + ');
}

/// Filtrdagi hamma xarajat: oylik jami ekranga yuklangan sahifalardan emas,
/// to'liq ro'yxatdan hisoblanadi.
final _allExpensesProvider = FutureProvider.autoDispose
    .family<List<Expense>, PagedQuery>((ref, query) async {
      const limit = 500;
      final repo = ref.watch(expensesRepositoryProvider);
      final out = <Expense>[];
      for (var page = 1; ; page++) {
        final p = await repo.list({
          ...query.params,
          'page': page,
          'limit': limit,
        });
        out.addAll(p.items);
        if (p.items.length < limit || out.length >= p.total) return out;
      }
    });

/// Xarajatlarni oylar bo'yicha guruhlash (sarlavha + qatorlar). Jami [all]
/// dan olinadi; `null` bo'lsa hali noma'lum.
List<Object> _groupByMonth(List<_Row> rows, List<_Row>? all) {
  String monthOf(_Row r) => apiMonth(parseApiDate(r.expense.date) ?? today());
  final market = <String, _Sums>{};
  final other = <String, _Sums>{};
  for (final r in all ?? const <_Row>[]) {
    final into = r.meta.kind == ExpenseKind.market ? market : other;
    _add(into.putIfAbsent(monthOf(r), () => {}), r.expense);
  }
  final out = <Object>[];
  String? current;
  for (final r in rows) {
    final key = monthOf(r);
    if (key != current) {
      current = key;
      final d = parseApiDate(r.expense.date) ?? today();
      final m = market[key] ?? const <String, Decimal>{};
      final o = other[key] ?? const <String, Decimal>{};
      out.add(
        _MonthHeader(
          DateTime(d.year, d.month),
          all == null ? null : _sumsText([m, o]),
          _sumsText([m]),
          _sumsText([o]),
        ),
      );
    }
    out.add(r);
  }
  return out;
}

/// O'z valyutasida, so'mga o'girilmaydi.
String _amountText(Expense e) => formatMoney(e.amount, e.currency);

String _price(Decimal p, String currency) => currency.toUpperCase() == 'USD'
    ? '\$${formatDecimal(p)}'
    : formatDecimal(p);

/// "200 dona × 1 500".
String _qtyLine(Decimal qty, String? unit, Decimal price, String currency) => [
  formatDecimal(qty),
  if ((unit ?? '').isNotEmpty) unit,
  '×',
  _price(price, currency),
].join(' ');

/// Bozor xaridi summasi ko'rinishi: "300 000 so'm" yoki "$300,00".
String _sumText(Decimal total, String currency) =>
    currency.toUpperCase() == 'USD'
    ? formatUsd(total)
    : formatSum(total.round().toBigInt().toInt());

/// Kategoriya rangi (turiga qarab).
Color _kindColor(BuildContext context, ExpenseKind kind) => switch (kind) {
  ExpenseKind.market => context.appPalette.accent,
  ExpenseKind.other => context.appPalette.success,
};

/// Xarajatlar (TZ 6.4; 2-versiya 8-band): bozor xaridlari va boshqa
/// xarajatlar, oylar bo'yicha, har oy jami so'mda.
class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  String _q = '';
  DateTimeRange? _range;
  ExpenseKind? _kind;
  String? _category;

  void _reload() {
    invalidateLists(ref);
    ref.invalidate(_allExpensesProvider);
  }

  Future<void> _open([Expense? e]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ExpenseFormScreen(expense: e)),
    );
    if (saved == true) _reload();
  }

  Future<void> _delete(Expense e) async {
    final ok = await confirmDelete(context, '${e.name} — ${_amountText(e)}');
    if (!ok || !mounted) return;
    final done = await runAction(
      context,
      () => ref.read(expensesRepositoryProvider).delete(e.id),
      success: "O'chirildi",
    );
    if (done) _reload();
  }

  bool _matches(_Row r) =>
      (_kind == null || r.meta.kind == _kind) &&
      (_category == null || r.meta.category == _category);

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final filial = ref.watch(selectedFilialProvider);
    final readOnly = ref.watch(readOnlyProvider(AppSection.expenses));
    final query = PagedQuery('/expenses', {
      'q': _q,
      'filial_id': filial,
      ...rangeParams(_range),
    }, Expense.fromJson);
    final value = ref.watch(pagedProvider(query));
    final notifier = ref.read(pagedProvider(query).notifier);
    final allRows = [
      for (final e in (value.value?.items ?? const <Object>[]).cast<Expense>())
        _Row(e, parseExpenseMeta(e.name, e.note)),
    ];
    // Hammasi yuklangan bo'lsa qo'shimcha so'rov kerak emas.
    final complete = (value.value?.hasMore ?? false)
        ? ref
              .watch(_allExpensesProvider(query))
              .value
              ?.map((e) => _Row(e, parseExpenseMeta(e.name, e.note)))
        : allRows;
    // Tanlangan tur kategoriyalari: ma'lumotnoma + ro'yxatda uchraganlari.
    final kind = _kind;
    final categories = kind == null
        ? const <String>[]
        : {
            ...(ref.watch(expenseCategoriesProvider).value ??
                    ExpenseCategories.defaults)
                .of(kind),
            for (final r in allRows)
              if (r.meta.kind == kind) r.meta.category,
          }.toList();
    final filtering = _kind != null || _category != null;
    // Sarlavhalar qo'shilgan ro'yxat; `total` keyingi sahifa borligini saqlaydi.
    final grouped = value.whenData((s) {
      final rows = allRows.where(_matches).toList();
      // Filtrda hech narsa chiqmasa — keyingi sahifalarni ham ko'ramiz.
      if (filtering && rows.isEmpty && s.hasMore && !s.loadingMore) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) notifier.loadMore();
        });
      }
      final items = _groupByMonth(rows, complete?.where(_matches).toList());
      return PagedState<Object>(
        items: items,
        total: items.length + (s.hasMore ? 1 : 0),
        page: s.page,
        loadingMore: s.loadingMore,
      );
    });

    return SectionScaffold(
      section: AppSection.expenses,
      title: l.sectionExpenses,
      fab: readOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _open(),
              icon: const Icon(Icons.add),
              label: Text(l.commonAdd),
            ),
      body: Column(
        children: [
          SearchBarRow(
            onChanged: (v) => setState(() => _q = v),
            chips: [
              dateRangeOption(
                context,
                _range,
                (r) => setState(() => _range = r),
              ),
            ],
          ),
          _FilterChips(
            options: [
              FilterOption(
                ExpensesStrings.filterAll,
                _kind == null,
                () => setState(() {
                  _kind = null;
                  _category = null;
                }),
              ),
              for (final k in ExpenseKind.values)
                FilterOption(
                  k.label,
                  _kind == k,
                  () => setState(() {
                    if (_kind != k) _category = null;
                    _kind = k;
                  }),
                ),
            ],
          ),
          if (categories.isNotEmpty)
            _FilterChips(
              options: [
                for (final c in categories)
                  FilterOption(
                    c,
                    _category == c,
                    () => setState(() => _category = _category == c ? null : c),
                  ),
              ],
            ),
          Expanded(
            child: PagedListView<Object>(
              value: grouped,
              onRefresh: () {
                ref.invalidate(_allExpensesProvider);
                return notifier.refresh();
              },
              onLoadMore: notifier.loadMore,
              isSectionHeader: (o) => o is _MonthHeader,
              empty: EmptyState(
                text: filtering
                    ? ExpensesStrings.emptyFiltered
                    : ExpensesStrings.empty,
                actionLabel: readOnly ? null : l.commonAdd,
                onAction: readOnly ? null : () => _open(),
              ),
              itemBuilder: (context, item) {
                if (item is _MonthHeader) {
                  return _MonthHeaderTile(
                    header: item,
                    showParts: _kind == null,
                  );
                }
                final r = item as _Row;
                final e = r.expense;
                return _ExpenseTile(
                  row: r,
                  onTap: readOnly ? null : () => _open(e),
                  onLongPress: readOnly
                      ? null
                      : () => showActionsSheet(
                          context,
                          title: e.name,
                          actions: [
                            LongPressAction(
                              label: l.commonEdit,
                              icon: Icons.edit_outlined,
                              onTap: () => _open(e),
                            ),
                            LongPressAction(
                              label: l.commonDelete,
                              icon: Icons.delete_outline,
                              destructive: true,
                              onTap: () => _delete(e),
                            ),
                          ],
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

/// Gorizontal filtr tugmalari qatori (bittasi tanlanadi).
class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.options});

  final List<FilterOption> options;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
    child: Row(
      children: [
        for (final o in options)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(o.label),
              selected: o.selected,
              onSelected: (_) => o.onTap(),
            ),
          ),
      ],
    ),
  );
}

/// Oy sarlavhasi: oy, katta jami, ostida bozor xaridlari va boshqasi.
class _MonthHeaderTile extends StatelessWidget {
  const _MonthHeaderTile({required this.header, required this.showParts});

  final _MonthHeader header;
  final bool showParts;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.sm,
        AppSpace.xl,
        AppSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            monthYear(header.month),
            style: TextStyle(
              fontSize: AppFont.title,
              fontWeight: FontWeight.w600,
              color: p.text,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              header.total ?? '…',
              maxLines: 1,
              style: TextStyle(
                fontSize: AppFont.headlineLarge,
                fontWeight: FontWeight.w800,
                color: p.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (showParts && header.total != null) ...[
            ValueLine(ExpensesStrings.marketPart, header.market),
            ValueLine(ExpensesStrings.otherPart, header.other),
          ],
        ],
      ),
    );
  }
}

/// Xarajat qatori: nom, kategoriya (rangli), miqdor × narx, sana va izoh.
class _ExpenseTile extends StatelessWidget {
  const _ExpenseTile({required this.row, this.onTap, this.onLongPress});

  final _Row row;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final e = row.expense;
    final m = row.meta;
    final d = parseApiDate(e.date);
    final qty = m.qty;
    final price = m.unitPrice;
    final p = context.appPalette;
    final sub = [
      if (d != null) formatDate(d),
      if (m.hasQty && qty != null && price != null)
        _qtyLine(qty, m.unit, price, e.currency),
      if ((m.note ?? '').isNotEmpty) m.note!,
    ].join(' · ');
    return RecordTile(
      title: m.title.isEmpty ? e.name : m.title,
      subtitle: sub.isEmpty ? null : sub,
      lines: [
        Row(
          children: [
            Flexible(
              child: Pill(m.category, color: _kindColor(context, m.kind)),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  formatMoney(e.amount, e.currency),
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: AppFont.titleLarge,
                    fontWeight: FontWeight.w700,
                    color: p.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
      onTap: onTap,
      onLongPress: onLongPress,
    );
  }
}

/// Oxirgi xarajatlar (tez tanlash uchun, eski ilovadagidek): tur, kategoriya
/// va nom.
final _recentExpensesProvider = FutureProvider.autoDispose<List<ExpenseMeta>>((
  ref,
) async {
  final page = await ref.watch(expensesRepositoryProvider).list({'limit': 50});
  final seen = <String>{};
  return [
    for (final e in page.items)
      if (parseExpenseMeta(e.name, e.note) case final m
          when m.title.isNotEmpty &&
              seen.add('${m.kind.name}|${m.category}|${m.title}'))
        m,
  ];
});

class _RecentNames extends ConsumerWidget {
  const _RecentNames({required this.kind, required this.onPick});

  final ExpenseKind kind;
  final ValueChanged<ExpenseMeta> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = (ref.watch(_recentExpensesProvider).value ?? const [])
        .where((m) => m.kind == kind)
        .take(8)
        .toList();
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final m in items)
            ActionChip(label: Text(m.title), onPressed: () => onPick(m)),
        ],
      ),
    );
  }
}

/// Kichik yorliq (ChoiceGroup / valyuta ustida).
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8, left: 4),
    child: Text(
      text,
      style: TextStyle(fontSize: 15, color: context.appPalette.muted),
    ),
  );
}

class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({super.key, this.expense});

  final Expense? expense;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen>
    with SaveFormMixin {
  late final ExpenseMeta? _meta = widget.expense == null
      ? null
      : parseExpenseMeta(widget.expense!.name, widget.expense!.note);
  late ExpenseKind? _kind = _meta?.kind;
  late String? _category = _meta?.category;
  late String? _unit = _meta?.unit;
  late final _name = TextEditingController(text: _meta?.title);
  late final _qty = TextEditingController(text: _meta?.qty?.toString());
  late final _price = TextEditingController(text: _meta?.unitPrice?.toString());
  late final _amount = TextEditingController(
    text: widget.expense == null ? '' : _trimZeros(widget.expense!.amount),
  );
  late final _note = TextEditingController(text: _meta?.note);
  late Currency _currency = Currency.parse(widget.expense?.currency);
  late DateTime _date = parseApiDate(widget.expense?.date) ?? today();
  int? _filialPick;

  static String _trimZeros(String s) =>
      s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;

  @override
  void dispose() {
    _name.dispose();
    _qty.dispose();
    _price.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  FormFieldValidator<String> _positive(String message) => (v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = parseDecimal(v);
    return (n == null || n <= Decimal.zero) ? message : null;
  };

  void _setKind(ExpenseKind k) => setState(() {
    if (_kind == k) return;
    _kind = k;
    _category = null;
  });

  Future<void> _save() async {
    final kind = _kind;
    if (kind == null) {
      formKey.currentState?.validate();
      return;
    }
    final repo = ref.read(expensesRepositoryProvider);
    final enc = encodeExpenseMeta(
      kind: kind,
      category: _category ?? '',
      title: _name.text,
      qty: parseDecimal(_qty.text),
      unit: _unit,
      unitPrice: parseDecimal(_price.text),
      sum: parseDecimal(_amount.text),
      note: _note.text,
    );
    final body = {
      'name': enc.name,
      'amount': enc.amount,
      'currency': _currency.api,
      'date': apiDate(_date),
      'note': enc.note,
    };
    final ok = await runSave((key) async {
      if (widget.expense == null) {
        final filial = ref.read(createFilialProvider) ?? _filialPick;
        await repo.create({...body, 'filial_id': filial}, key);
      } else {
        await repo.update(widget.expense!.id, body);
      }
    });
    if (ok && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final kind = _kind;
    final market = kind == ExpenseKind.market;
    final known = kind == null
        ? const <String>[]
        : (ref.watch(expenseCategoriesProvider).value ??
                  ExpenseCategories.defaults)
              .of(kind);
    final category = _category;
    final categories = [
      ...known,
      if (category != null && !known.contains(category)) category,
    ];
    final qty = parseDecimal(_qty.text);
    final price = parseDecimal(_price.text);
    final hasTotal =
        qty != null &&
        price != null &&
        qty > Decimal.zero &&
        price > Decimal.zero;
    return FormPage(
      title: widget.expense == null
          ? ExpensesStrings.newExpense
          : ExpensesStrings.editExpense,
      formKey: formKey,
      saving: saving,
      onSave: _save,
      children: [
        if (widget.expense == null)
          FilialFormField(
            value: _filialPick,
            onChanged: (v) => setState(() => _filialPick = v),
            serverError: err('filial_id'),
          ),
        FormField<ExpenseKind>(
          initialValue: _kind,
          validator: (_) => _kind == null ? ExpensesStrings.kindRequired : null,
          builder: (field) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _FieldLabel(req(ExpensesStrings.kind)),
                ChoiceGroup<ExpenseKind>(
                  choices: [
                    for (final k in ExpenseKind.values)
                      Choice(k, k.label, dot: _kindColor(context, k)),
                  ],
                  value: _kind,
                  onChanged: (k) {
                    field.didChange(k);
                    _setKind(k);
                  },
                ),
                if (field.errorText != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6, left: 4),
                    child: Text(
                      field.errorText!,
                      style: TextStyle(
                        color: palette.danger,
                        fontSize: AppFont.caption,
                      ),
                    ),
                  ),
                if (market)
                  Padding(
                    padding: const EdgeInsets.only(top: 10, left: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 18,
                          color: palette.muted,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            ExpensesStrings.fabricNote,
                            style: TextStyle(
                              fontSize: AppFont.caption,
                              color: palette.muted,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (kind != null) ...[
          AppDropdown<String>(
            label: ExpensesStrings.category,
            value: _category,
            items: categories,
            itemLabel: (c) => c,
            required: true,
            onChanged: (c) => setState(() => _category = c),
          ),
          AppTextField(
            controller: _name,
            label: ExpensesStrings.name,
            hint: market ? ExpensesStrings.nameHintMarket : null,
            required: true,
            serverError: err('name'),
          ),
          if (widget.expense == null)
            _RecentNames(
              kind: kind,
              onPick: (m) => setState(() {
                _name.text = m.title;
                _category = m.category;
                if (m.unit != null) _unit = m.unit;
              }),
            ),
          if (market) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _qty,
                    label: ExpensesStrings.qty,
                    required: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [decimalInput],
                    validator: _positive(ExpensesStrings.qtyPositive),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppDropdown<String>(
                    label: ExpensesStrings.unit,
                    value: _unit,
                    items: [
                      ...kMarketUnits,
                      if (_unit != null && !kMarketUnits.contains(_unit))
                        _unit!,
                    ],
                    itemLabel: (u) => u,
                    required: true,
                    onChanged: (u) => setState(() => _unit = u),
                  ),
                ),
              ],
            ),
            AppTextField(
              controller: _price,
              label: ExpensesStrings.unitPrice,
              required: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [decimalInput],
              validator: _positive(ExpensesStrings.pricePositive),
              serverError: err('amount'),
              onChanged: (_) => setState(() {}),
            ),
          ] else
            AppTextField(
              controller: _amount,
              label: ExpensesStrings.amount,
              required: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [decimalInput],
              validator: _positive(ExpensesStrings.amountPositive),
              serverError: err('amount'),
            ),
          _FieldLabel(req(ExpensesStrings.currency)),
          CurrencyToggle(
            value: _currency,
            onChanged: (c) => setState(() => _currency = c),
          ),
          if (market && hasTotal)
            Padding(
              padding: const EdgeInsets.only(bottom: 14, left: 4),
              child: Text(
                '${_qtyLine(qty, _unit, price, _currency.api)} = '
                '${_sumText(qty * price, _currency.api)}',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: palette.text,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          DateField(
            label: ExpensesStrings.date,
            value: _date,
            serverError: err('date'),
            onChanged: (d) => setState(() => _date = d),
          ),
          AppTextField(
            controller: _note,
            label: ExpensesStrings.note,
            hint: market ? ExpensesStrings.noteHintMarket : null,
            maxLines: 2,
            serverError: err('note'),
          ),
        ],
      ],
    );
  }
}
