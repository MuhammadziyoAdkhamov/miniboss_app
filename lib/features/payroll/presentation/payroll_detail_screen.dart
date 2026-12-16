import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/ios_kit.dart'
    show AppCard, GroupRow, GroupSection;
import '../../../core/widgets/paged_list.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart';
import '../../../theme/tokens.dart';
import '../data/payroll_providers.dart';
import '../domain/pay_half.dart';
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
    this.half,
  });

  final int workerId;
  final String name;
  final DateTime month;

  /// Berilmasa — bugungi 15 kunlik davr (o'tgan oyda butun oy).
  final PayHalf? half;

  @override
  ConsumerState<PayrollDetailScreen> createState() =>
      _PayrollDetailScreenState();
}

class _PayrollDetailScreenState extends ConsumerState<PayrollDetailScreen> {
  late DateTime _month = widget.month;
  late PayHalf _half = widget.half ?? PayHalf.forMonth(_month);

  Future<void> _openForm(Widget form) async {
    final saved = await Navigator.of(context)
        .push<bool>(MaterialPageRoute(builder: (_) => form));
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
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(widget.name),
        ),
      ),
      floatingActionButton: readOnly
          ? null
          : FloatingActionButton.extended(
              icon: const Icon(Icons.payments_outlined),
              label: const Text(PayrollStrings.actions),
              onPressed: () => showActionsSheet(
                context,
                actions: [
                  LongPressAction(
                    label: PayrollStrings.giveAdvance,
                    icon: Icons.payments_outlined,
                    onTap: () =>
                        _openForm(AdvanceFormScreen(workerId: widget.workerId)),
                  ),
                  LongPressAction(
                    label: PayrollStrings.giveSalary,
                    icon: Icons.account_balance_wallet_outlined,
                    onTap: () => _openForm(
                      PaymentFormScreen(
                        month: _month,
                        half: _half,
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
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
            child: HalfSwitcher(
              month: _month,
              value: _half,
              onChanged: (h) => setState(() => _half = h),
            ),
          ),
          Expanded(
            child: AsyncBody<WorkerPayroll>(
              value: value,
              onRetry: refresh,
              data: (w) {
                final s = w.summary;
                final p = context.appPalette;
                final month = apiMonth(_month);
                bool shown(bool isFirst) =>
                    _half == PayHalf.full ||
                    isFirst == (_half == PayHalf.first);
                final view = payView(s, firstHalfOf(w), _half);
                final works = [
                  for (final x in w.works)
                    if (shown(inFirstHalf(x.date))) x,
                ];
                final advances = [
                  for (final a in w.advances)
                    if (shown(inFirstHalf(a.date))) a,
                ];
                final payments = [
                  for (final x in w.payments)
                    if (shown(paidInFirstHalf(x.period, x.date, month))) x,
                ];
                return RefreshIndicator(
                  onRefresh: refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(
                      AppSpace.lg,
                      AppSpace.md,
                      AppSpace.lg,
                      112,
                    ),
                    children: [
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              children: [
                                StageBadge(s.stage, size: 40),
                                const SizedBox(width: AppSpace.md),
                                Expanded(
                                  child: Text(
                                    '${s.stage.position} · '
                                    '${l.qtyPcs(groupDigits(view.row.qty))}',
                                    style: TextStyle(
                                      fontSize: AppFont.bodyLarge,
                                      fontWeight: FontWeight.w600,
                                      color: p.text,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpace.sm),
                            PayLines(view: view, half: _half),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpace.xl),
                      GroupSection(
                        title: PayrollStrings.paymentsList,
                        children: [
                          if (payments.isEmpty)
                            const _EmptyLine(PayrollStrings.noPayments),
                          for (final x in payments)
                            GroupRow(
                              icon: Icons.account_balance_wallet_outlined,
                              iconColor: AppColors.green,
                              title: _date(x.date),
                              subtitle: [
                                '${_period(x.period)} uchun',
                                if ((x.note ?? '').isNotEmpty) x.note!,
                              ].join(' · '),
                              value: formatSum(x.amountUzs),
                              onLongPress: readOnly
                                  ? null
                                  : () => showActionsSheet(
                                      context,
                                      title: formatSum(x.amountUzs),
                                      actions: [
                                        LongPressAction(
                                          label: l.commonDelete,
                                          icon: Icons.delete_outline,
                                          destructive: true,
                                          onTap: () => _deletePayment(x),
                                        ),
                                      ],
                                    ),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpace.xl),
                      GroupSection(
                        title: PayrollStrings.advancesList,
                        children: [
                          if (advances.isEmpty)
                            const _EmptyLine(PayrollStrings.noAdvances),
                          for (final a in advances)
                            GroupRow(
                              icon: Icons.payments_outlined,
                              iconColor: AppColors.orange,
                              title: _date(a.date),
                              subtitle: (a.note ?? '').isEmpty ? null : a.note,
                              value: formatSum(a.amountUzs),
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
                        ],
                      ),
                      const SizedBox(height: AppSpace.xl),
                      GroupSection(
                        title: PayrollStrings.works,
                        children: [
                          if (works.isEmpty)
                            const _EmptyLine(PayrollStrings.noWorks),
                          for (final x in works) _workRow(x, s.stage),
                        ],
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
    padding: const EdgeInsets.all(AppSpace.lg),
    child: SizedBox(
      width: double.infinity,
      child: Text(
        text,
        style: TextStyle(
          fontSize: AppFont.body,
          color: context.appPalette.muted,
        ),
      ),
    ),
  );
}

/// Ish qatori: model, sana, dona × stavka, summa. Bo'lim nomi faqat
/// hodimning o'z bo'limidan boshqa bo'lsa yoziladi.
Widget _workRow(WorkLine w, Stage own) {
  final stage = Stage.parse(w.stage);
  return GroupRow(
    icon: stage.icon,
    iconColor: stage.color,
    title: (w.modelName ?? '').isEmpty ? '—' : w.modelName!,
    subtitle: [
      [_date(w.date), if (stage != own) stage.title].join(' · '),
      '${groupDigits(w.qty)} dona × ${formatSum(w.rateUzs)}',
    ].join('\n'),
    value: formatSum(w.amountUzs),
  );
}
