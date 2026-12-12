import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../ish_yozish/presentation/model_work_card.dart';
import '../data/salary_repository.dart';
import '../../../core/theme/tokens.dart';
import 'amount_line.dart';

class MySalaryScreen extends ConsumerWidget {
  const MySalaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(authProvider);
    if (state is! AuthLoggedIn) return const SizedBox.shrink();
    final mine = ref.watch(mySalaryProvider(state.user.id));

    Widget line(String label, Object value, {Color? color, bool big = false}) =>
        AmountLine(
          label: label,
          value: somText(context, value),
          color: color,
          big: big,
        );

    return AppShell(
      title: l.mySalary,
      activePath: Routes.mySalary,
      child: AsyncValueView(
        value: mine,
        onRetry: () => ref.invalidate(mySalaryProvider(state.user.id)),
        builder: (list) => PageList(
          onRefresh: () => ref.invalidate(mySalaryProvider(state.user.id)),
          children: [
            if (list.isEmpty)
              const EmptyState(icon: CupertinoIcons.money_dollar_circle),
            for (final m in list)
              SectionCard(
                title: rangeLabel(context, m.period.start, m.period.end),
                trailing: Pill(
                  m.period.closed ? l.periodClosed : l.periodOpen,
                  color: m.period.closed
                      ? context.appPalette.muted
                      : context.appPalette.success,
                ),
                // Avval pul (eng muhimi), keyin qilingan ish ro'yxati.
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    line(l.earnedForWork, m.row.earned),
                    line(
                      l.bonus,
                      m.row.bonus,
                      color: context.appPalette.success,
                    ),
                    line(
                      l.penalty,
                      m.row.penalty,
                      color: context.appPalette.danger,
                    ),
                    const Divider(),
                    line(l.salaryTotal, m.row.total, big: true),
                    line(
                      l.paidLabel,
                      m.row.paid,
                      color: context.appPalette.success,
                    ),
                    line(l.balanceLabel, m.row.balance, big: true),
                    if (!m.row.fixed) ...[
                      const SizedBox(height: AppSpace.lg),
                      Text(
                        l.workDone,
                        style: TextStyle(
                          fontSize: AppFont.bodyLarge,
                          fontWeight: FontWeight.w700,
                          color: context.appPalette.text,
                        ),
                      ),
                      const SizedBox(height: AppSpace.sm),
                      WorkBreakdown(
                        workerId: m.row.workerId,
                        from: m.period.start,
                        to: m.period.end,
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
