import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/paged_list.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/stage_style.dart';
import '../data/payroll_providers.dart';
import '../domain/payroll.dart';
import '../payroll_strings.dart';
import 'payroll_forms.dart';
import 'widgets/payroll_widgets.dart';

String _date(String s) {
  final d = parseApiDate(s);
  return d == null ? s : formatDate(d);
}

/// Hodimning oy tafsiloti: hisob, ishlar, avanslar, berilgan oylik.
class PayrollDetailScreen extends ConsumerStatefulWidget {
  const PayrollDetailScreen({
    super.key,
    required this.workerId,
    required this.name,
    required this.month,
  });

  final int workerId;
  final String name;
  final DateTime month;

  @override
  ConsumerState<PayrollDetailScreen> createState() =>
      _PayrollDetailScreenState();
}

class _PayrollDetailScreenState extends ConsumerState<PayrollDetailScreen> {
  late DateTime _month = widget.month;

  Future<void> _openForm(Widget form) async {
    final saved = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => form));
    if (saved == true) invalidatePayroll(ref);
  }

  Future<void> _deleteAdvance(Advance a) async {
    final l = AppL10n.of(context);
    final ok = await confirmDelete(
      context,
      '${PayrollStrings.advances} ${formatSum(a.amountUzs)} (${_date(a.date)})',
    );
    if (!ok || !mounted) return;
    final done = await runAction(
      context,
      () => ref.read(payrollRepositoryProvider).advances.delete(a.id),
      success: l.commonSaved,
    );
    if (done) invalidatePayroll(ref);
  }

  Future<void> _deletePayment(SalaryPayment p) async {
    final l = AppL10n.of(context);
    final ok = await confirmDelete(
      context,
      '${PayrollStrings.paid} ${formatSum(p.amountUzs)} (${_date(p.date)})',
    );
    if (!ok || !mounted) return;
    final done = await runAction(
      context,
      () => ref.read(payrollRepositoryProvider).payments.delete(p.id),
      success: l.commonSaved,
    );
    if (done) invalidatePayroll(ref);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final readOnly = ref.watch(readOnlyProvider(AppSection.payroll));
    final key = (widget.workerId, apiMonth(_month));
    final value = ref.watch(workerPayrollProvider(key));
    Future<void> refresh() => ref.refresh(workerPayrollProvider(key).future);

    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      floatingActionButton: readOnly
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text(PayrollStrings.actions),
              onPressed: () => showActionsSheet(
                context,
                actions: [
                  LongPressAction(
                    label: PayrollStrings.giveAdvance,
                    icon: Icons.payments_outlined,
                    onTap: () => _openForm(
                      AdvanceFormScreen(workerId: widget.workerId),
                    ),
                  ),
                  LongPressAction(
                    label: PayrollStrings.giveSalary,
                    icon: Icons.account_balance_wallet_outlined,
                    onTap: () => _openForm(
                      PaymentFormScreen(
                        month: _month,
                        workerId: widget.workerId,
                      ),
                    ),
                  ),
                ],
              ),
            ),
      body: Column(
        children: [
          MonthSwitcher(
            month: _month,
            onChanged: (m) => setState(() => _month = m),
          ),
          Expanded(
            child: AsyncBody<WorkerPayroll>(
              value: value,
              onRetry: refresh,
              data: (w) {
                final s = w.summary;
                final scheme = Theme.of(context).colorScheme;
                return RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 96),
                    children: [
                      Card(
                        margin: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  StageBadge(s.stage, size: 32),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      '${s.stage.position} · ${l.qtyPcs('${s.qty}')}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleSmall,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 18,
                                runSpacing: 6,
                                children: [
                                  MoneyCell(
                                    PayrollStrings.opening,
                                    s.openingUzs,
                                  ),
                                  MoneyCell(
                                    PayrollStrings.earned,
                                    s.earnedUzs,
                                  ),
                                  MoneyCell(
                                    PayrollStrings.advances,
                                    s.advancesUzs,
                                  ),
                                  MoneyCell(PayrollStrings.paid, s.paidUzs),
                                  MoneyCell(
                                    PayrollStrings.closing,
                                    s.closingUzs,
                                    highlight: true,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SectionHeader(PayrollStrings.works),
                      if (w.works.isEmpty)
                        const _EmptyLine(PayrollStrings.noWorks)
                      else
                        for (final x in w.works) _WorkTile(x),
                      const SectionHeader(PayrollStrings.advancesList),
                      if (w.advances.isEmpty)
                        const _EmptyLine(PayrollStrings.noAdvances)
                      else
                        for (final a in w.advances)
                          ListTile(
                            leading: Icon(
                              Icons.payments_outlined,
                              color: scheme.primary,
                            ),
                            title: Text(formatSum(a.amountUzs)),
                            subtitle: Text(
                              [
                                _date(a.date),
                                if ((a.note ?? '').isNotEmpty) a.note!,
                              ].join(' · '),
                            ),
                            onLongPress: readOnly
                                ? null
                                : () => showActionsSheet(
                                    context,
                                    title: formatSum(a.amountUzs),
                                    actions: [
                                      LongPressAction(
                                        label: l.commonEdit,
                                        icon: Icons.edit_outlined,
                                        onTap: () => _openForm(
                                          AdvanceFormScreen(advance: a),
                                        ),
                                      ),
                                      LongPressAction(
                                        label: l.commonDelete,
                                        icon: Icons.delete_outline,
                                        destructive: true,
                                        onTap: () => _deleteAdvance(a),
                                      ),
                                    ],
                                  ),
                          ),
                      const SectionHeader(PayrollStrings.paymentsList),
                      if (w.payments.isEmpty)
                        const _EmptyLine(PayrollStrings.noPayments)
                      else
                        for (final p in w.payments)
                          ListTile(
                            leading: Icon(
                              Icons.account_balance_wallet_outlined,
                              color: scheme.primary,
                            ),
                            title: Text(formatSum(p.amountUzs)),
                            subtitle: Text(
                              [
                                _date(p.date),
                                '${PayrollStrings.month}: ${_period(p.period)}',
                                if ((p.note ?? '').isNotEmpty) p.note!,
                              ].join(' · '),
                            ),
                            onLongPress: readOnly
                                ? null
                                : () => showActionsSheet(
                                    context,
                                    title: formatSum(p.amountUzs),
                                    actions: [
                                      LongPressAction(
                                        label: l.commonDelete,
                                        icon: Icons.delete_outline,
                                        destructive: true,
                                        onTap: () => _deletePayment(p),
                                      ),
                                    ],
                                  ),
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

String _period(String period) {
  final d = DateTime.tryParse('$period-01');
  return d == null ? period : monthYear(d);
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    child: Text(
      text,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
    ),
  );
}

/// Ish qatori: sana, model, bosqich, dona × stavka, summa.
class _WorkTile extends StatelessWidget {
  const _WorkTile(this.w);

  final WorkLine w;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final stage = Stage.parse(w.stage);
    return ListTile(
      leading: StageBadge(stage, size: 36),
      title: Text((w.modelName ?? '').isEmpty ? '—' : w.modelName!),
      subtitle: Text(
        [
          _date(w.date),
          w.stageName.isEmpty ? stage.title : w.stageName,
          '${l.qtyPcs('${w.qty}')} × ${formatSum(w.rateUzs)}',
        ].join(' · '),
      ),
      trailing: Text(
        formatSum(w.amountUzs),
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}
