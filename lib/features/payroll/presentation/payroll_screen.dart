import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/detail_sheet.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/ios_kit.dart' show AppCard, ValueLine;
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart';
import '../../../theme/tokens.dart';
import '../data/payroll_providers.dart';
import '../domain/pay_half.dart';
import '../domain/payroll.dart';
import '../payroll_strings.dart';
import 'payroll_detail_screen.dart';
import 'payroll_forms.dart';
import 'widgets/payroll_widgets.dart';

/// Oylik va avans (TZ 6.10): oy, 15 kunlik davr, lavozim chiplari,
/// hodimlar hisobi.
class PayrollScreen extends ConsumerStatefulWidget {
  const PayrollScreen({super.key});

  @override
  ConsumerState<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends ConsumerState<PayrollScreen> {
  DateTime _month = DateTime(today().year, today().month);
  late PayHalf _half = PayHalf.forMonth(_month);
  Stage? _position;

  Future<void> _openForm(Widget form) async {
    final saved = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => form));
    if (saved == true) invalidatePayroll(ref);
  }

  void _openWorker(PayrollRow r) {
    // Tafsilot ro'yxatdagi bilan bir xil, yangi son ko'rsatsin.
    ref.invalidate(workerPayrollProvider((r.workerId, apiMonth(_month))));
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => PayrollDetailScreen(
            workerId: r.workerId,
            name: r.fullName,
            month: _month,
            half: _half,
          ),
        ),
      ),
    );
  }

  /// "Ishladi" bosilganda: davr ishlari (Jami = ishladi).
  void _showEarned(PayrollRow r) {
    final repo = ref.read(payrollRepositoryProvider);
    final month = apiMonth(_month);
    final half = _half;
    unawaited(
      showDetailSheet(
        context,
        title: '${r.fullName} · ${half.title(_month)}',
        load: () async {
          final w = await repo.worker(r.workerId, month);
          return [
            for (final x in w.works)
              if (half == PayHalf.full ||
                  inFirstHalf(x.date) == (half == PayHalf.first))
                _workRow(x),
          ];
        },
        formatTotal: (t) => formatSum(t.toInt()),
      ),
    );
  }

  void _showActions() => showActionsSheet(
    context,
    actions: [
      LongPressAction(
        label: PayrollStrings.giveAdvance,
        icon: Icons.payments_outlined,
        onTap: () => _openForm(const AdvanceFormScreen()),
      ),
      LongPressAction(
        label: PayrollStrings.giveSalary,
        icon: Icons.account_balance_wallet_outlined,
        onTap: () => _openForm(PaymentFormScreen(month: _month, half: _half)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final filial = ref.watch(selectedFilialProvider);
    final readOnly = ref.watch(readOnlyProvider(AppSection.payroll));
    final key = (apiMonth(_month), filial);
    final value = ref.watch(halvedPayrollProvider(key));
    Future<void> refresh() => ref.refresh(halvedPayrollProvider(key).future);

    return SectionScaffold(
      section: AppSection.payroll,
      title: l.sectionPayroll,
      fab: readOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: _showActions,
              icon: const Icon(Icons.payments_outlined),
              label: const Text(PayrollStrings.actions),
            ),
      body: Column(
        children: [
          MonthSwitcher(
            month: _month,
            onChanged: (m) => setState(() => _month = m),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
            child: HalfSwitcher(
              month: _month,
              value: _half,
              onChanged: (h) => setState(() => _half = h),
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(l.commonAll),
                    selected: _position == null,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _position = null),
                  ),
                ),
                for (final s in Stage.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: Icon(
                        s.icon,
                        size: 18,
                        color: _position == s ? Colors.white : s.color,
                      ),
                      label: Text(s.position),
                      selected: _position == s,
                      selectedColor: s.color,
                      labelStyle: TextStyle(
                        color: _position == s ? Colors.white : s.color,
                        fontWeight: FontWeight.w600,
                      ),
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _position = s),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: AsyncBody<HalvedPayroll>(
              value: value,
              onRetry: refresh,
              data: (data) {
                final first = data.first;
                if (first == null && _half != PayHalf.full) {
                  return ErrorState(
                    error: data.firstError ?? 'error',
                    onRetry: refresh,
                  );
                }
                final rows = [
                  for (final r in data.payroll.rows)
                    if (_position == null || r.stage == _position)
                      payView(r, first?[r.workerId], _half),
                ];
                return RefreshIndicator(
                  onRefresh: refresh,
                  child: rows.isEmpty
                      ? LayoutBuilder(
                          builder: (context, c) => SingleChildScrollView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            child: SizedBox(
                              height: c.maxHeight,
                              child: const EmptyState(
                                text: PayrollStrings.empty,
                              ),
                            ),
                          ),
                        )
                      : ListView.separated(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            AppSpace.lg,
                            AppSpace.sm,
                            AppSpace.lg,
                            112,
                          ),
                          itemCount: rows.length + 1,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: AppSpace.md),
                          itemBuilder: (context, i) {
                            if (i == 0) {
                              return _TotalsCard(
                                rows: rows,
                                half: _half,
                                month: _month,
                              );
                            }
                            final v = rows[i - 1];
                            return _PayrollRowTile(
                              view: v,
                              half: _half,
                              onEarnedTap: () => _showEarned(v.row),
                              onTap: () => _openWorker(v.row),
                            );
                          },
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

/// Ish qatori → Tafsilot yozuvi: sana, model, bosqich, dona × stavka = summa.
DetailRow _workRow(WorkLine w) {
  final d = parseApiDate(w.date);
  final model = w.modelName;
  final stage = w.stageName.isEmpty ? Stage.parse(w.stage).title : w.stageName;
  return DetailRow(
    date: d == null ? w.date : formatDate(d),
    title: model == null || model.isEmpty ? '—' : model,
    subtitle: '$stage · ${groupDigits(w.qty)} dona × ${formatSum(w.rateUzs)}',
    value: formatSum(w.amountUzs),
    amount: w.amountUzs,
  );
}

/// Jami: eng katta son — qolgan pul, ostida u nimadan chiqqani.
class _TotalsCard extends StatelessWidget {
  const _TotalsCard({
    required this.rows,
    required this.half,
    required this.month,
  });

  final List<PayView> rows;
  final PayHalf half;
  final DateTime month;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    int sum(int Function(PayView v) of) => rows.fold(0, (a, v) => a + of(v));
    final left = sum((v) => v.left);
    final debts = sum((v) => v.left < 0 ? -v.left : 0);
    final opening = sum((v) => v.row.openingUzs);
    final later = sum((v) => v.laterPaid);
    String minus(int v) => v == 0 ? formatSum(0) : '− ${formatSum(v)}';
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '${PayrollStrings.total} · ${half.title(month)}',
            style: TextStyle(fontSize: AppFont.body, color: p.muted),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              formatSum(left),
              style: TextStyle(
                fontSize: AppFont.headlineLarge,
                fontWeight: FontWeight.w800,
                color: left < 0 ? p.danger : p.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          Text(
            PayrollStrings.closing,
            style: TextStyle(fontSize: AppFont.body, color: p.muted),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpace.sm),
            child: Divider(height: 1),
          ),
          if (opening != 0)
            ValueLine(
              half == PayHalf.second
                  ? PayrollStrings.openingHalf
                  : PayrollStrings.opening,
              formatSum(opening),
              color: opening < 0 ? p.danger : null,
            ),
          ValueLine(
            PayrollStrings.earned,
            '+ ${formatSum(sum((v) => v.row.earnedUzs))}',
          ),
          ValueLine(
            PayrollStrings.advances,
            minus(sum((v) => v.row.advancesUzs)),
          ),
          ValueLine(PayrollStrings.paid, minus(sum((v) => v.row.paidUzs))),
          if (later != 0) ValueLine(PayrollStrings.laterPaid, minus(later)),
          // Qarzdor bor: beriladigan pul qoldiqdan ko'p bo'ladi.
          if (debts > 0) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpace.sm),
              child: Divider(height: 1),
            ),
            ValueLine(PayrollStrings.toPay, formatSum(left + debts)),
            ValueLine(PayrollStrings.debts, formatSum(debts), color: p.danger),
          ],
        ],
      ),
    );
  }
}

class _PayrollRowTile extends StatelessWidget {
  const _PayrollRowTile({
    required this.view,
    required this.half,
    required this.onTap,
    required this.onEarnedTap,
  });

  final PayView view;
  final PayHalf half;
  final VoidCallback onTap;
  final VoidCallback onEarnedTap;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final p = context.appPalette;
    final row = view.row;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StageBadge(row.stage, size: 40, enabled: row.isActive),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row.fullName,
                      style: TextStyle(
                        fontSize: AppFont.title,
                        fontWeight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                    Text(
                      [
                        row.stage.position,
                        l.qtyPcs(groupDigits(row.qty)),
                        if (!row.isActive) l.workerFired,
                      ].join(' · '),
                      style: TextStyle(fontSize: AppFont.label, color: p.muted),
                    ),
                  ],
                ),
              ),
              Icon(
                CupertinoIcons.chevron_forward,
                size: AppIcon.sm,
                color: p.chevron,
              ),
            ],
          ),
          const SizedBox(height: AppSpace.sm),
          PayLines(view: view, half: half, onEarnedTap: onEarnedTap),
        ],
      ),
    );
  }
}
