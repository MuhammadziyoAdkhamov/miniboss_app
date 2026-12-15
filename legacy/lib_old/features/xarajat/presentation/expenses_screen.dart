import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/finance/currency_rate.dart';
import '../../../core/data/branch_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/sync/offline_writer.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/expense_repository.dart';
import '../domain/expense_models.dart';
import '../../../core/theme/tokens.dart';

Decimal? _money(String s) => parseMoney(s);

/// Bozorlik: omborchi bozordan nima olib kelgani va qancha to'lagani.
/// Bos hammasini ko'radi va xato yozilganini sabab bilan bekor qiladi.
class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  var _period = ExpensePeriod.day;
  int _branch = 0;

  /// Tur filtri: -1 — hammasi, aks holda [ExpenseKind.index].
  int _kind = -1;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final auth = ref.watch(authProvider);
    final isBos = auth is AuthLoggedIn && auth.user.role == Role.bos;
    final allBranches =
        auth is AuthLoggedIn &&
        (auth.user.role == Role.bos || auth.user.role == Role.admin);
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    // Filial filtri faqat ko'rinib turganda ishlaydi: filiallar 1 tagacha
    // kamaysa yoki tanlangani ro'yxatdan chiqsa — "Hammasi".
    final showBranches = allBranches && branches.length > 1;
    final branchFilter = showBranches && branches.any((b) => b.id == _branch)
        ? _branch
        : 0;
    final value = ref.watch(expensesProvider(_period));
    return AppShell(
      title: l.purchases,
      activePath: Routes.expenses,
      fab: FloatingActionButton.extended(
        onPressed: () => openExpenseForm(context),
        icon: const Icon(CupertinoIcons.plus),
        label: Text(l.addPurchase),
      ),
      child: PageList(
        withFab: true,
        onRefresh: () => ref.invalidate(expensesProvider(_period)),
        children: [
          // Filtrlar bir joyda: davr, filial (bos/admin), tur.
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _FilterRow(
                child: ChoiceGroup<ExpensePeriod>(
                  choices: [
                    Choice(ExpensePeriod.day, l.today),
                    Choice(ExpensePeriod.week, l.thisWeekShort),
                    Choice(ExpensePeriod.month, l.thisMonth),
                    Choice(ExpensePeriod.year, l.thisYear),
                  ],
                  value: _period,
                  onChanged: (p) => setState(() => _period = p),
                ),
              ),
              if (showBranches) ...[
                const SizedBox(height: AppSpace.sm),
                _FilterRow(
                  child: ChoiceGroup<int>(
                    choices: [
                      Choice(0, l.allBranches),
                      for (final b in branches)
                        Choice(b.id, branchName(context, b.id, branches)),
                    ],
                    value: branchFilter,
                    onChanged: (v) => setState(() => _branch = v),
                  ),
                ),
              ],
              const SizedBox(height: AppSpace.sm),
              _FilterRow(
                child: ChoiceGroup<int>(
                  choices: [
                    Choice(-1, l.all),
                    for (final k in ExpenseKind.values)
                      Choice(k.index, expenseKindLabel(context, k)),
                  ],
                  value: _kind,
                  onChanged: (v) => setState(() => _kind = v),
                ),
              ),
            ],
          ),
          AsyncValueView(
            value: value,
            onRetry: () => ref.invalidate(expensesProvider(_period)),
            builder: (all) {
              final list = [
                for (final e in all)
                  if ((branchFilter == 0 || e.branchId == branchFilter) &&
                      (_kind < 0 || e.kind.index == _kind))
                    e,
              ];
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GroupSection(
                    children: [
                      GroupRow(
                        icon: CupertinoIcons.cart_fill,
                        iconColor: AppColors.orange,
                        title: l.spentTotal,
                        value: somText(context, expenseTotal(list)),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpace.lg),
                  if (list.isEmpty)
                    const EmptyState(icon: CupertinoIcons.cart)
                  else
                    GroupSection(
                      children: [
                        for (final e in list)
                          GroupRow(
                            title: e.name,
                            subtitle: [
                              shortDate(e.date),
                              expenseKindLabel(context, e.kind),
                              if (e.cancelled) l.cancelledMark,
                              if (e.note case final n? when n.isNotEmpty) n,
                            ].join(' · '),
                            value: _amountText(context, e),
                            valueColor: e.cancelled
                                ? context.appPalette.muted
                                : null,
                            onLongPress: isBos && !e.cancelled && e.id > 0
                                ? () => _cancel(e)
                                : null,
                          ),
                      ],
                    ),
                  if (isBos && list.any((e) => !e.cancelled)) ...[
                    const SizedBox(height: AppSpace.sm),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.xs,
                      ),
                      child: Text(
                        l.longPressCancel,
                        style: TextStyle(
                          fontSize: AppFont.caption,
                          color: context.appPalette.muted,
                        ),
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _cancel(Expense e) async {
    final l = context.l10n;
    final reason = await askText(
      context,
      title: '${e.name}: ${l.cancelReason}',
      label: l.note,
    );
    if (reason == null || reason.trim().isEmpty || !mounted) return;
    try {
      await ref.read(expenseRepositoryProvider).cancel(e.id, reason);
      if (mounted) context.toast(l.saved);
    } catch (err) {
      if (mounted) context.toastError(err);
    }
  }
}

/// "50 $ (605 000 so'm)" — dollarda kiritilgan bo'lsa, aks holda so'm.
String _amountText(BuildContext context, Expense e) {
  final usd = e.originalAmount;
  if (e.currency == 'USD' && usd != null) {
    return '${fmtNum(usd)} \$ (${somText(context, e.amount)})';
  }
  return somText(context, e.amount);
}

/// Xarajat yozish oynasi (Bozorlik sahifasi va bosh sahifadan).
Future<void> openExpenseForm(BuildContext context) async {
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _ExpenseForm(),
  );
  if (saved == true && context.mounted) context.toast(context.l10n.saved);
}

class _ExpenseForm extends ConsumerStatefulWidget {
  const _ExpenseForm();

  @override
  ConsumerState<_ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends ConsumerState<_ExpenseForm> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();
  bool _busy = false;
  int? _branch;
  ExpenseKind _kind = ExpenseKind.market;

  /// Summa dollarda kiritilyaptimi (kurs avtomatik).
  bool _usd = false;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      final auth = ref.read(authProvider);
      if (auth is! AuthLoggedIn) return;
      // Filialsiz omborchi ham filialni o'zi tanlaydi.
      final mustChoose = auth.user.picksBranch;
      int? branchId;
      if (mustChoose) {
        final branches = await ref.read(branchesProvider.future);
        if (_branch == null || !branches.any((b) => b.id == _branch)) {
          if (mounted) context.toast(context.l10n.branchRequired);
          return;
        }
        branchId = _branch;
      } else {
        branchId = auth.user.branch;
        if (branchId == null || branchId == 0) {
          if (mounted) context.toast(context.l10n.branchNotAssigned);
          return;
        }
      }
      final entered = _money(_amount.text)!;
      final rate = _usd ? ref.read(usdRateProvider).value : null;
      if (_usd && rate == null) {
        if (mounted) context.toast(context.l10n.usdRateMissing);
        return;
      }
      await ref
          .read(expenseRepositoryProvider)
          .add(
            name: _name.text,
            amount: rate == null ? entered : rate.toSom(entered),
            note: _note.text,
            branchId: branchId,
            kind: _kind,
            usd: rate == null ? null : entered,
            rate: rate?.rate,
          );
      if (mounted) Navigator.pop(context, true);
    } on QueuedWrite catch (e) {
      // Navbatga tushdi: oyna yopiladi, foydalanuvchi "navbatga qo'shildi" ni ko'radi.
      if (!mounted) return;
      context.toastError(e);
      Navigator.pop(context, false);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final auth = ref.watch(authProvider);
    final canChooseBranch = auth is AuthLoggedIn && auth.user.picksBranch;
    final branchesState = ref.watch(branchesProvider);
    final branches = branchesState.value ?? const <Branch>[];
    final branchId = canChooseBranch
        ? _branch
        : auth is AuthLoggedIn
        ? auth.user.branch
        : null;
    final branchReady =
        branchId != null &&
        branchId > 0 &&
        (!canChooseBranch || branches.any((b) => b.id == branchId));
    final amount = _money(_amount.text);
    final ready =
        _name.text.trim().length >= 2 &&
        amount != null &&
        amount > Decimal.zero;
    // Tez-tez olinadiganlar: shu oydagi nomlar, bosilsa maydonga tushadi.
    final recent = <String>{
      for (final e
          in ref.watch(expensesProvider(ExpensePeriod.month)).value ??
              const <Expense>[])
        if (!e.cancelled) e.name,
    }.take(8);
    final rate = ref.watch(usdRateProvider).value;
    // Tartib: qayerga (filial) → qanday xarajat → nima → qancha → izoh.
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpace.lg,
                0,
                AppSpace.lg,
                AppSpace.sm,
              ),
              child: Text(
                l.addPurchase,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (canChooseBranch) ...[
                      _FieldLabel(l.branchLabel),
                      branchesState.when(
                        data: (loaded) => loaded.isEmpty
                            ? Text(
                                l.branchUnavailable,
                                style: TextStyle(
                                  fontSize: AppFont.body,
                                  color: context.appPalette.muted,
                                ),
                              )
                            : Wrap(
                                spacing: AppSpace.sm,
                                runSpacing: AppSpace.sm,
                                children: [
                                  for (final b in loaded)
                                    ChoiceChip(
                                      label: Text(
                                        branchName(context, b.id, loaded),
                                      ),
                                      selected: _branch == b.id,
                                      onSelected: (_) =>
                                          setState(() => _branch = b.id),
                                    ),
                                ],
                              ),
                        error: (_, _) => Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: () => ref.invalidate(branchesProvider),
                            icon: const Icon(CupertinoIcons.refresh),
                            label: Text(l.retry),
                          ),
                        ),
                        loading: () => const LinearProgressIndicator(),
                      ),
                    ],
                    if (!canChooseBranch && !branchReady)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.sm),
                        child: Text(
                          l.branchNotAssigned,
                          style: TextStyle(
                            fontSize: AppFont.body,
                            color: context.appPalette.danger,
                          ),
                        ),
                      ),
                    _FieldLabel(l.expenseKind),
                    Wrap(
                      spacing: AppSpace.sm,
                      runSpacing: AppSpace.sm,
                      children: [
                        for (final k in ExpenseKind.values)
                          ChoiceChip(
                            label: Text(expenseKindLabel(context, k)),
                            selected: _kind == k,
                            onSelected: (_) => setState(() {
                              // Ijara, svet kabi turlarda nom o'zi yoziladi.
                              if (_name.text.trim().isEmpty ||
                                  ExpenseKind.values.any(
                                    (x) =>
                                        expenseKindLabel(context, x) ==
                                        _name.text,
                                  )) {
                                _name.text =
                                    k == ExpenseKind.market ||
                                        k == ExpenseKind.other
                                    ? ''
                                    : expenseKindLabel(context, k);
                              }
                              _kind = k;
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.lg),
                    TextField(
                      controller: _name,
                      autofocus: true,
                      maxLength: 255,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => setState(() {}),
                      style: const TextStyle(fontSize: AppFont.bodyLarge),
                      decoration: InputDecoration(
                        labelText: l.purchaseName,
                        counterText: '',
                      ),
                    ),
                    // Tez-tez olinadiganlar: bosilsa nom maydoniga tushadi.
                    if (recent.isNotEmpty) ...[
                      const SizedBox(height: AppSpace.sm),
                      Wrap(
                        spacing: AppSpace.sm,
                        runSpacing: AppSpace.sm,
                        children: [
                          for (final n in recent)
                            ActionChip(
                              label: Text(n),
                              onPressed: () => setState(() => _name.text = n),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpace.xl),
                    ChoiceGroup<bool>(
                      choices: [
                        Choice(false, l.currencySom),
                        Choice(true, l.currencyUsd),
                      ],
                      value: _usd,
                      onChanged: (v) => setState(() => _usd = v),
                    ),
                    const SizedBox(height: AppSpace.md),
                    TextField(
                      controller: _amount,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9., ]')),
                      ],
                      onChanged: (_) => setState(() {}),
                      style: TextStyle(
                        fontSize: AppFont.headlineLarge,
                        fontWeight: FontWeight.w600,
                        color: context.appPalette.text,
                      ),
                      decoration: InputDecoration(
                        labelText: l.purchaseAmount,
                        suffixText: _usd ? l.currencyUsd : l.som,
                        helperText: !_usd
                            ? null
                            : switch (rate) {
                                final r? => l.usdRateValue(fmtNum(r.rate)),
                                null => l.usdRateMissing,
                              },
                      ),
                    ),
                    if (amount != null && amount > Decimal.zero)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpace.sm),
                        child: Text(
                          switch ((_usd, rate)) {
                            (true, final r?) =>
                              '${fmtNum(amount)} \$ = ${somText(context, r.toSom(amount).round())}',
                            _ => somText(context, amount),
                          },
                          style: TextStyle(
                            fontSize: AppFont.bodyLarge,
                            fontWeight: FontWeight.w700,
                            color: context.appPalette.text,
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpace.lg),
                    TextField(
                      controller: _note,
                      maxLength: 255,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: l.note,
                        counterText: '',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // "Saqlash" doim pastda, klaviatura ustida.
            Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: AppButton(
                label: l.save,
                icon: CupertinoIcons.checkmark,
                busy: _busy,
                onPressed: ready && branchReady && !_busy ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Filtr tugmalari bitta qatorda, sig'masa yonga suriladi: ro'yxat tepaga
/// yaqin turadi.
class _FilterRow extends StatelessWidget {
  const _FilterRow({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    physics: const BouncingScrollPhysics(),
    child: child,
  );
}

/// Forma ichidagi bo'lim nomi ("Filial", "Turi", ...).
class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: AppSpace.lg, bottom: AppSpace.sm),
    child: Text(
      text,
      style: TextStyle(
        fontSize: AppFont.body,
        fontWeight: FontWeight.w600,
        color: context.appPalette.text,
      ),
    ),
  );
}

/// Xarajat turi nomi.
String expenseKindLabel(BuildContext context, ExpenseKind k) {
  final l = context.l10n;
  return switch (k) {
    ExpenseKind.rent => l.expenseKindRent,
    ExpenseKind.utilities => l.expenseKindUtilities,
    ExpenseKind.market => l.expenseKindMarket,
    ExpenseKind.other => l.expenseKindOther,
  };
}
