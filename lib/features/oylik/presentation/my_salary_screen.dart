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

class MySalaryScreen extends ConsumerWidget {
  const MySalaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(authProvider);
    if (state is! AuthLoggedIn) return const SizedBox.shrink();
    final mine = ref.watch(mySalaryProvider(state.user.id));

    Widget line(String label, Object value, {Color? color}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: AppFont.body,
                color: context.appPalette.muted,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.sm),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                somText(context, value),
                style: TextStyle(
                  fontSize: AppFont.title,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ),
        ],
      ),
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
            if (list.isEmpty) const EmptyState(),
            for (final m in list)
              SectionCard(
                title: rangeLabel(context, m.period.start, m.period.end),
                trailing: Pill(
                  m.period.closed ? l.periodClosed : l.periodOpen,
                  color: m.period.closed
                      ? context.appPalette.muted
                      : context.appPalette.success,
                ),
                child: Column(
                  children: [
                    if (!m.row.fixed) ...[
                      WorkBreakdown(
                        workerId: m.row.workerId,
                        from: m.period.start,
                        to: m.period.end,
                      ),
                      const SizedBox(height: AppSpace.sm),
                    ],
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
                    line(
                      l.salaryTotal,
                      m.row.total,
                      color: context.appPalette.text,
                    ),
                    line(l.paidLabel, m.row.paid),
                    line(l.balanceLabel, m.row.balance),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
