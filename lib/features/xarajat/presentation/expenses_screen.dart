import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/sync/offline_writer.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../data/expense_repository.dart';
import '../domain/expense_models.dart';

Decimal? _money(String s) =>
    Decimal.tryParse(s.replaceAll(' ', '').replaceAll(',', '.'));

/// Bozorlik: omborchi bozordan nima olib kelgani va qancha to'lagani.
/// Bos hammasini ko'radi va xato yozilganini sabab bilan bekor qiladi.
class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
  var _period = ExpensePeriod.day;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final auth = ref.watch(authProvider);
    final isBos = auth is AuthLoggedIn && auth.user.role == Role.bos;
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
          ChoiceGroup<ExpensePeriod>(
            choices: [
              Choice(ExpensePeriod.day, l.today),
              Choice(ExpensePeriod.week, l.thisWeekShort),
              Choice(ExpensePeriod.month, l.thisMonth),
              Choice(ExpensePeriod.year, l.thisYear),
            ],
            value: _period,
            onChanged: (p) => setState(() => _period = p),
          ),
          AsyncValueView(
            value: value,
            onRetry: () => ref.invalidate(expensesProvider(_period)),
            builder: (list) => Column(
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
                const SizedBox(height: 14),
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
                            if (e.cancelled) l.cancelledMark,
                            if (e.note case final n? when n.isNotEmpty) n,
                          ].join(' · '),
                          value: somText(context, e.amount),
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
                  const SizedBox(height: 8),
                  Text(
                    l.longPressCancel,
                    style: TextStyle(
                      fontSize: 14,
                      color: context.appPalette.muted,
                    ),
                  ),
                ],
              ],
            ),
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
      await ref
          .read(expenseRepositoryProvider)
          .add(
            name: _name.text,
            amount: _money(_amount.text)!,
            note: _note.text,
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
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l.addPurchase,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: true,
              maxLength: 255,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                labelText: l.purchaseName,
                counterText: '',
              ),
            ),
            if (recent.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final n in recent)
                    ActionChip(
                      label: Text(n, style: const TextStyle(fontSize: 15)),
                      onPressed: () => setState(() => _name.text = n),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9., ]')),
              ],
              onChanged: (_) => setState(() {}),
              style: TextStyle(fontSize: 28, color: context.appPalette.text),
              decoration: InputDecoration(
                labelText: l.purchaseAmount,
                suffixText: l.som,
              ),
            ),
            if (amount != null && amount > Decimal.zero)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  somText(context, amount),
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: context.appPalette.text,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _note,
              maxLength: 255,
              decoration: InputDecoration(labelText: l.note, counterText: ''),
            ),
            const SizedBox(height: 16),
            GoldButton(
              label: l.save,
              icon: CupertinoIcons.checkmark,
              busy: _busy,
              onPressed: ready && !_busy ? _save : null,
            ),
          ],
        ),
      ),
    );
  }
}
