import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../theme/stage_style.dart';
import '../data/payroll_providers.dart';
import '../domain/payroll.dart';
import '../payroll_strings.dart';
import 'payroll_detail_screen.dart';
import 'payroll_forms.dart';
import 'widgets/payroll_widgets.dart';

/// Oylik va avans (TZ 6.10): oy, lavozim chiplari, hodimlar hisobi.
class PayrollScreen extends ConsumerStatefulWidget {
  const PayrollScreen({super.key});

  @override
  ConsumerState<PayrollScreen> createState() => _PayrollScreenState();
}

class _PayrollScreenState extends ConsumerState<PayrollScreen> {
  DateTime _month = DateTime(today().year, today().month);
  Stage? _position;

  Future<void> _openForm(Widget form) async {
    final saved = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => form));
    if (saved == true) invalidatePayroll(ref);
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
        onTap: () => _openForm(PaymentFormScreen(month: _month)),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final filial = ref.watch(selectedFilialProvider);
    final readOnly = ref.watch(readOnlyProvider(AppSection.payroll));
    final key = (apiMonth(_month), filial);
    final value = ref.watch(payrollMonthProvider(key));
    Future<void> refresh() => ref.refresh(payrollMonthProvider(key).future);

    return SectionScaffold(
      section: AppSection.payroll,
      title: l.sectionPayroll,
      fab: readOnly
          ? null
          : FloatingActionButton.extended(
              onPressed: _showActions,
              icon: const Icon(Icons.add),
              label: const Text(PayrollStrings.actions),
            ),
      body: Column(
        children: [
          MonthSwitcher(
            month: _month,
            onChanged: (m) => setState(() => _month = m),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(l.commonAll),
                    selected: _position == null,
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
            child: AsyncBody<Payroll>(
              value: value,
              onRetry: refresh,
              data: (p) {
                final rows = _position == null
                    ? p.rows
                    : p.rows.where((r) => r.stage == _position).toList();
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
                          padding: const EdgeInsets.only(bottom: 96),
                          itemCount: rows.length + 1,
                          separatorBuilder: (_, _) =>
                              const Divider(height: 1, indent: 16),
                          itemBuilder: (context, i) {
                            if (i == 0) {
                              return _TotalsCard(
                                totals: _position == null && p.totals.isNotEmpty
                                    ? p.totals
                                    : _sum(rows),
                              );
                            }
                            final r = rows[i - 1];
                            return _PayrollRowTile(
                              row: r,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => PayrollDetailScreen(
                                    workerId: r.workerId,
                                    name: r.fullName,
                                    month: _month,
                                  ),
                                ),
                              ),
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

  static Map<String, dynamic> _sum(List<PayrollRow> rows) {
    var o = 0, q = 0, e = 0, a = 0, pd = 0, c = 0;
    for (final r in rows) {
      o += r.openingUzs;
      q += r.qty;
      e += r.earnedUzs;
      a += r.advancesUzs;
      pd += r.paidUzs;
      c += r.closingUzs;
    }
    return {
      'opening_uzs': o,
      'qty': q,
      'earned_uzs': e,
      'advances_uzs': a,
      'paid_uzs': pd,
      'closing_uzs': c,
    };
  }
}

int _int(Object? v) => v is num ? v.toInt() : int.tryParse('$v') ?? 0;

class _TotalsCard extends StatelessWidget {
  const _TotalsCard({required this.totals});

  final Map<String, dynamic> totals;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              [
                PayrollStrings.total,
                if (totals.containsKey('qty'))
                  l.qtyPcs('${_int(totals['qty'])}'),
              ].join(' · '),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            _Cells(
              opening: _int(totals['opening_uzs']),
              earned: _int(totals['earned_uzs']),
              advances: _int(totals['advances_uzs']),
              paid: _int(totals['paid_uzs']),
              closing: _int(totals['closing_uzs']),
            ),
          ],
        ),
      ),
    );
  }
}

/// Besh ustun: o'tgan oydan, ishladi, avans, berildi, qoldiq.
class _Cells extends StatelessWidget {
  const _Cells({
    required this.opening,
    required this.earned,
    required this.advances,
    required this.paid,
    required this.closing,
  });

  final int opening, earned, advances, paid, closing;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 18,
    runSpacing: 6,
    children: [
      MoneyCell(PayrollStrings.opening, opening),
      MoneyCell(PayrollStrings.earned, earned),
      MoneyCell(PayrollStrings.advances, advances),
      MoneyCell(PayrollStrings.paid, paid),
      MoneyCell(PayrollStrings.closing, closing, highlight: true),
    ],
  );
}

class _PayrollRowTile extends StatelessWidget {
  const _PayrollRowTile({required this.row, required this.onTap});

  final PayrollRow row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StageBadge(row.stage, size: 40, enabled: row.isActive),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.fullName, style: theme.textTheme.titleMedium),
                  Text(
                    '${row.stage.position} · ${l.qtyPcs('${row.qty}')}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _Cells(
                    opening: row.openingUzs,
                    earned: row.earnedUzs,
                    advances: row.advancesUzs,
                    paid: row.paidUzs,
                    closing: row.closingUzs,
                  ),
                ],
              ),
            ),
            const Icon(CupertinoIcons.chevron_forward),
          ],
        ),
      ),
    );
  }
}
