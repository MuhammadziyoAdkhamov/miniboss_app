import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/filial_field.dart';
import '../../../core/widgets/form_page.dart';
import '../../../core/widgets/paged_list.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../core/widgets/date_range.dart';
import '../../../core/widgets/search_row.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../domain/expense.dart';
import '../../reference/reference_data.dart';
import '../expenses_strings.dart';
import 'expense_kind_demo.dart';

/// Oy sarlavhasi (ro'yxat ichida).
class _MonthHeader {
  const _MonthHeader(this.month, this.totalUzs, [this.marketUzs = 0]);

  final DateTime month;
  final int totalUzs;

  /// Bozor xaridlari jami (demo: izoh prefiksidan).
  final int marketUzs;

  int get otherUzs => totalUzs - marketUzs;
}

/// Yuklangan xarajatlarni oylar bo'yicha guruhlash (sarlavha + qatorlar).
List<Object> _groupByMonth(List<Expense> items) {
  final out = <Object>[];
  String? current;
  var headerIdx = -1;
  var total = 0;
  var market = 0;
  for (final e in items) {
    final d = parseApiDate(e.date) ?? today();
    final key = apiMonth(d);
    if (key != current) {
      if (headerIdx >= 0) {
        out[headerIdx] = _MonthHeader(
          (out[headerIdx] as _MonthHeader).month,
          total,
          market,
        );
      }
      current = key;
      total = 0;
      market = 0;
      headerIdx = out.length;
      out.add(_MonthHeader(DateTime(d.year, d.month), 0));
    }
    total += e.amountUzs;
    if (parseExpenseNote(e.note).kind == ExpenseKind.market) {
      market += e.amountUzs;
    }
    out.add(e);
  }
  if (headerIdx >= 0) {
    out[headerIdx] = _MonthHeader(
      (out[headerIdx] as _MonthHeader).month,
      total,
      market,
    );
  }
  return out;
}

String _amountText(Expense e) {
  final main = formatMoney(e.amount, e.currency);
  return e.currency.toUpperCase() == 'USD'
      ? '$main (${formatSum(e.amountUzs)})'
      : main;
}

/// Xarajatlar (TZ 6.4): oylar bo'yicha, har oy jami so'mda.
class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  String _q = '';
  DateTimeRange? _range;

  /// Tur bo'yicha filtr (demo, faqat qurilmada): null — hammasi.
  ExpenseKind? _kindFilter;

  Future<void> _open([Expense? e]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ExpenseFormScreen(expense: e)),
    );
    if (saved == true) invalidateLists(ref);
  }

  Future<void> _delete(Expense e) async {
    final l = AppL10n.of(context);
    final ok = await confirmDelete(context, '${e.name} — ${_amountText(e)}');
    if (!ok || !mounted) return;
    final done = await runAction(
      context,
      () => ref.read(expensesRepositoryProvider).delete(e.id),
      success: l.commonSaved,
    );
    if (done) invalidateLists(ref);
  }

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
    // Sarlavhalar qo'shilgan ro'yxat; `total` keyingi sahifa borligini saqlaydi.
    final grouped = value.whenData((s) {
      final all = s.items.cast<Expense>();
      final items = _groupByMonth([
        for (final e in all)
          if (_kindFilter == null ||
              parseExpenseNote(e.note).kind == _kindFilter)
            e,
      ]);
      return PagedState<Object>(
        items: items,
        total: items.length + (s.hasMore ? 1 : 0),
        page: s.page,
        loadingMore: s.loadingMore,
      );
    });
    final theme = Theme.of(context);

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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    children: [
                      for (final k in <ExpenseKind?>[
                        null,
                        ...ExpenseKind.values,
                      ])
                        ChoiceChip(
                          label: Text(switch (k) {
                            null => 'Hammasi',
                            ExpenseKind.market => 'Bozor xaridi',
                            ExpenseKind.other => 'Boshqa',
                          }),
                          selected: _kindFilter == k,
                          onSelected: (_) => setState(() => _kindFilter = k),
                        ),
                    ],
                  ),
                ),
                const DemoBadge(),
              ],
            ),
          ),
          Expanded(
            child: PagedListView<Object>(
              value: grouped,
              onRefresh: notifier.refresh,
              onLoadMore: notifier.loadMore,
              isSectionHeader: (o) => o is _MonthHeader,
              empty: EmptyState(
                text: ExpensesStrings.empty,
                actionLabel: readOnly ? null : l.commonAdd,
                onAction: readOnly ? null : () => _open(),
              ),
              itemBuilder: (context, item) {
                if (item is _MonthHeader) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(32, 8, 32, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                monthYear(item.month),
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              formatSum(item.totalUzs),
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Bozor xaridlari: ${formatSum(item.marketUzs)} · '
                          'Boshqa: ${formatSum(item.otherUzs)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  );
                }
                final e = item as Expense;
                final d = parseApiDate(e.date);
                final info = parseExpenseNote(e.note);
                return ListTile(
                  minTileHeight: 60,
                  title: Text(e.name),
                  subtitle: Text(
                    [
                      if (d != null) formatDate(d),
                      ?info.category,
                      if (info.quantity != null)
                        [info.quantity!, ?info.unit].join(' '),
                      if (info.note.isNotEmpty) info.note,
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    _amountText(e),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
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

/// Oxirgi xarajat nomlari (tez tanlash uchun, eski ilovadagidek).
final _recentExpenseNamesProvider = FutureProvider.autoDispose<List<String>>((
  ref,
) async {
  final page = await ref.watch(expensesRepositoryProvider).list({'limit': 50});
  return {for (final e in page.items) e.name.trim()}
      .where((n) => n.isNotEmpty)
      .take(8)
      .toList();
});

class _RecentNames extends ConsumerWidget {
  const _RecentNames({required this.onPick});

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final names = ref.watch(_recentExpenseNamesProvider).value ?? const [];
    if (names.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final n in names)
            ActionChip(label: Text(n), onPressed: () => onPick(n)),
        ],
      ),
    );
  }
}

class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({super.key, this.expense});

  final Expense? expense;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen>
    with SaveFormMixin {
  late final _name = TextEditingController(text: widget.expense?.name);
  late final _amount = TextEditingController(
    text: widget.expense == null ? '' : _trimZeros(widget.expense!.amount),
  );
  // Demo: tur/kategoriya/miqdor izoh prefiksidan tiklanadi.
  late final ExpenseKindInfo _info = parseExpenseNote(widget.expense?.note);
  late final _note = TextEditingController(text: _info.note);
  late final _qty = TextEditingController(text: _info.quantity);
  late ExpenseKind _kind = _info.kind;
  late String? _category = _info.category;
  late String? _unit = _info.unit;
  late Currency _currency = Currency.parse(widget.expense?.currency);
  late DateTime _date = parseApiDate(widget.expense?.date) ?? today();
  int? _filialPick;

  static String _trimZeros(String s) =>
      s.contains('.') ? s.replaceFirst(RegExp(r'\.?0+$'), '') : s;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _note.dispose();
    _qty.dispose();
    super.dispose();
  }

  String? _positive(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final n = double.tryParse(v.replaceAll(' ', '').replaceAll(',', '.'));
    return (n == null || n <= 0) ? ExpensesStrings.amountPositive : null;
  }

  Future<void> _save() async {
    final repo = ref.read(expensesRepositoryProvider);
    // Demo: serverda tur maydonlari yo'q — izoh boshiga yoziladi.
    final market = _kind == ExpenseKind.market;
    final note = buildExpenseNote(
      kind: _kind,
      category: _category,
      quantity: market ? _qty.text : null,
      unit: market ? _unit : null,
      note: _note.text,
    );
    final body = {
      'name': _name.text.trim(),
      'amount': _amount.text.replaceAll(' ', '').replaceAll(',', '.'),
      'currency': _currency.api,
      'date': apiDate(_date),
      'note': note.isEmpty ? null : note,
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
    final categories =
        (ref.watch(expenseCategoriesProvider).value ??
                ExpenseCategories.defaults)
            .of(_kind);
    return FormPage(
      title: widget.expense == null
          ? ExpensesStrings.newExpense
          : ExpensesStrings.editExpense,
      formKey: formKey,
      saving: saving,
      onSave: _save,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<ExpenseKind>(
                  segments: [
                    for (final k in ExpenseKind.values)
                      ButtonSegment(value: k, label: Text(k.label)),
                  ],
                  selected: {_kind},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) => setState(() {
                    _kind = s.first;
                    _category = null;
                  }),
                ),
              ),
              const SizedBox(width: 8),
              const DemoBadge(),
            ],
          ),
        ),
        if (categories.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in categories)
                  ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (v) => setState(() => _category = v ? c : null),
                  ),
              ],
            ),
          ),
        if (_kind == ExpenseKind.market) ...[
          AppTextField(
            controller: _qty,
            label: 'Miqdor',
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [decimalInput],
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final u in kMarketUnits)
                  ChoiceChip(
                    label: Text(u),
                    selected: _unit == u,
                    onSelected: (v) => setState(() => _unit = v ? u : null),
                  ),
              ],
            ),
          ),
        ],
        if (widget.expense == null)
          FilialFormField(
            value: _filialPick,
            onChanged: (v) => setState(() => _filialPick = v),
            serverError: err('filial_id'),
          ),
        AppTextField(
          controller: _name,
          label: ExpensesStrings.name,
          required: true,
          serverError: err('name'),
        ),
        if (widget.expense == null)
          _RecentNames(onPick: (n) => setState(() => _name.text = n)),
        AppTextField(
          controller: _amount,
          label: ExpensesStrings.amount,
          required: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [decimalInput],
          validator: _positive,
          serverError: err('amount'),
        ),
        CurrencyToggle(
          value: _currency,
          onChanged: (c) => setState(() => _currency = c),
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
          maxLines: 2,
          serverError: err('note'),
        ),
      ],
    );
  }
}
