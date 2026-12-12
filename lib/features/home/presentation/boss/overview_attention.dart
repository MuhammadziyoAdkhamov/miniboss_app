part of '../boss_overview.dart';

/// Diqqat: faqat bor narsalar chiqadi (bo'lmasa — umuman ko'rinmaydi).
class _Attention extends ConsumerWidget {
  const _Attention();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final today = tashkentToday();
    final s = ref.watch(financeProvider).value;
    final orders = ref.watch(ordersProvider).value ?? const <Order>[];
    final overdue = orders
        .where(
          (o) =>
              (o.status == OrderStatus.yangi ||
                  o.status == OrderStatus.jarayonda) &&
              o.isOverdue(today),
        )
        .length;
    final periods = ref.watch(periodsProvider).value ?? const [];
    final current = periods
        .where((p) => !today.isBefore(p.start) && !today.isAfter(p.end))
        .firstOrNull;
    final report = current == null
        ? null
        : ref.watch(salaryReportProvider(current.id)).value;
    final due = report == null
        ? Decimal.zero
        : report.totalPayable - report.totalPaid;

    final rows = <Widget>[
      if (overdue > 0)
        _AlertRow(
          icon: CupertinoIcons.clock_fill,
          color: AppColors.red,
          title: l.overdueOrders(overdue),
          onTap: () => context.go(Routes.orders),
        ),
      if (due > Decimal.zero && current != null)
        _AlertRow(
          icon: CupertinoIcons.creditcard_fill,
          color: AppColors.orange,
          title: l.salaryDue,
          value: somText(context, due),
          subtitle: rangeLabel(context, current.start, current.end),
          onTap: () => context.go(Routes.salary),
        ),
      if (s != null && s.unpricedSales > 0)
        _AlertRow(
          icon: CupertinoIcons.tag_fill,
          color: AppColors.orange,
          title: l.unpricedSalesWarn(s.unpricedSales),
          onTap: () => context.go(Routes.sales),
        ),
      if (s != null && s.debt > Decimal.zero)
        _AlertRow(
          icon: CupertinoIcons.person_crop_circle_badge_exclam,
          color: AppColors.red,
          title: l.debtNow,
          value: somText(context, s.debt),
          onTap: () => context.go(Routes.sales),
        ),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.xl),
      child: GroupSection(title: l.attention, children: rows),
    );
  }
}

/// Diqqat qatori: summa nom ostida, katta — nom torayib qolmaydi.
class _AlertRow extends StatelessWidget {
  const _AlertRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
    this.value,
    this.subtitle,
  });
  final IconData icon;
  final Color color;
  final String title;
  final VoidCallback onTap;
  final String? value;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTap + AppSpace.lg),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.md,
            AppSpace.md,
          ),
          child: Row(
            children: [
              IconBadge(icon: icon, color: color, size: AppIcon.xl),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: AppFont.bodyLarge,
                        fontWeight: FontWeight.w600,
                        color: p.text,
                      ),
                    ),
                    if (value case final v?)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          v,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: AppFont.titleLarge,
                            fontWeight: FontWeight.w800,
                            color: p.text,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    if (subtitle case final s?)
                      Text(
                        s,
                        style: TextStyle(
                          fontSize: AppFont.caption,
                          color: p.muted,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Icon(
                CupertinoIcons.chevron_forward,
                size: AppIcon.sm,
                color: p.chevron,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
