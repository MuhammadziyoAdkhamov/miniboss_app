part of '../boss_overview.dart';

/// Pul bloki: eng kattasi foyda, keyin tushum va chiqim, so'ng sotildi,
/// tayyor mahsulot va pul oqimi qatorlari.
class _MoneyBlock extends ConsumerWidget {
  const _MoneyBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final stock = ref.watch(stockProvider).value;
    final ready = stock == null ? null : stockSetCount(stock);
    final prev = ref.watch(previousSalesProvider).value;
    return AsyncValueView(
      value: ref.watch(financeProvider),
      onRetry: () => ref.invalidate(financeProvider),
      builder: (s) {
        final loss = s.profit < Decimal.zero;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProfitCard(
              label: l.profit,
              value: somText(context, s.profit.round()),
              color: loss ? p.danger : p.success,
              hint: s.report == null ? l.profitHint : l.profitHintExact,
              onTap: () => context.push(Routes.finance),
            ),
            const SizedBox(height: AppSpace.md),
            _MoneyPair(
              left: _MoneyCard(
                label: l.income,
                value: somText(context, s.income),
                note: prev == null
                    ? null
                    : percentChange(
                        s.income.toDouble(),
                        prev.income.toDouble(),
                      ),
                color: p.success,
                onTap: () => context.push(Routes.finance),
              ),
              right: _MoneyCard(
                label: l.expense,
                value: somText(context, s.expense.round()),
                color: p.danger,
                onTap: () => context.push(Routes.finance),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            _StatGroup(
              children: [
                _StatRow(
                  icon: CupertinoIcons.bag_fill,
                  color: AppColors.pink,
                  label: l.kpiSold,
                  value: l.pcsShort(s.salesPieces),
                  note: prev == null
                      ? null
                      : percentChange(s.salesPieces, prev.pieces),
                  onTap: () => context.go(Routes.sales),
                ),
                _StatRow(
                  icon: CupertinoIcons.cube_box_fill,
                  color: AppColors.indigo,
                  label: l.readyStock,
                  value: ready == null ? '—' : l.pcsShort(ready),
                  onTap: () => context.go(Routes.sales),
                ),
                _StatRow(
                  icon: CupertinoIcons.arrow_right_arrow_left,
                  color: s.cashNet < Decimal.zero ? p.danger : AppColors.teal,
                  label: l.cashFlow,
                  value: somText(context, s.cashNet.round()),
                  valueColor: s.cashNet < Decimal.zero ? p.danger : null,
                  onTap: () => context.push(Routes.finance),
                ),
              ],
            ),
            _Footnote(l.cashFlowHint),
          ],
        );
      },
    );
  }
}

/// Bitta filial puli: shu filial sotuvlari, ularning tannarxi va xarajatlari.
class _BranchMoney extends ConsumerWidget {
  const _BranchMoney({required this.branch});
  final int branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    return AsyncValueView(
      value: ref.watch(profitReportProvider(branch)),
      onRetry: () => ref.invalidate(profitReportProvider(branch)),
      builder: (r) {
        if (r == null) return const EmptyState();
        final loss = r.profit < Decimal.zero;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProfitCard(
              label: l.profit,
              value: somText(context, r.profit.round()),
              color: loss ? p.danger : p.success,
              hint: l.profitHintExact,
              onTap: () => context.push(Routes.finance),
            ),
            const SizedBox(height: AppSpace.md),
            _MoneyPair(
              left: _MoneyCard(
                label: l.income,
                value: somText(context, r.income.round()),
                color: p.success,
                onTap: () => context.go(Routes.sales),
              ),
              right: _MoneyCard(
                label: l.expense,
                value: somText(
                  context,
                  (r.costOfSales + r.expenses + r.defects).round(),
                ),
                color: p.danger,
                onTap: () => context.go(Routes.expenses),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            GroupSection(
              children: [
                GroupRow(
                  title: l.costOfSales,
                  value: somText(context, r.costOfSales.round()),
                ),
                GroupRow(
                  title: l.expensesTitle,
                  value: somText(context, r.expenses.round()),
                  onTap: () => context.go(Routes.expenses),
                ),
                if (r.defects > Decimal.zero)
                  GroupRow(
                    title: l.defectsCost,
                    value: somText(context, r.defects.round()),
                  ),
                GroupRow(
                  title: l.kpiSold,
                  value: l.pcsShort(r.soldParts),
                  onTap: () => context.go(Routes.sales),
                ),
              ],
            ),
            if (r.uncostedSales > 0)
              _Footnote(l.uncostedWarn(r.uncostedSales), color: p.danger),
          ],
        );
      },
    );
  }
}

/// Eng katta karta: foyda. Rangli fon, eng katta raqam.
class _ProfitCard extends StatelessWidget {
  const _ProfitCard({
    required this.label,
    required this.value,
    required this.color,
    required this.hint,
    required this.onTap,
  });
  final String label;
  final String value;
  final Color color;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Material(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppRadius.round),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.xl,
            AppSpace.lg,
            AppSpace.lg,
            AppSpace.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: AppFont.title,
                        fontWeight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                  ),
                  Icon(
                    CupertinoIcons.chevron_forward,
                    size: AppIcon.sm,
                    color: p.chevron,
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: AppFont.hero,
                    fontWeight: FontWeight.w800,
                    color: color,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                hint,
                style: TextStyle(fontSize: AppFont.caption, color: p.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ikki karta yonma-yon, balandligi teng.
class _MoneyPair extends StatelessWidget {
  const _MoneyPair({required this.left, required this.right});
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: left),
        const SizedBox(width: AppSpace.md),
        Expanded(child: right),
      ],
    ),
  );
}

/// O'rta karta: tushum va chiqim.
class _MoneyCard extends StatelessWidget {
  const _MoneyCard({
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
    this.note,
  });
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;

  /// O'tgan davrga nisbatan ("+12%").
  final String? note;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.md,
            AppSpace.md,
          ),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: color, width: AppSpace.xs),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFont.body,
                  fontWeight: FontWeight.w600,
                  color: p.muted,
                ),
              ),
              const SizedBox(height: AppSpace.xxs),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: AppFont.headline,
                    fontWeight: FontWeight.w800,
                    color: p.text,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              if (note case final n?) ...[
                const SizedBox(height: AppSpace.xxs),
                _Delta(n),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// O'tgan davrga nisbatan o'zgarish: o'sish yashil, kamayish qizil.
class _Delta extends StatelessWidget {
  const _Delta(this.change);
  final String change;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Text(
      context.l10n.vsPrevious(change),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: AppFont.caption,
        fontWeight: FontWeight.w600,
        color: change.startsWith('+') ? p.success : p.danger,
      ),
    );
  }
}

/// Oq yaxlit karta ichida [_StatRow] qatorlari, oralarida chiziq.
class _StatGroup extends StatelessWidget {
  const _StatGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Material(
    color: context.appPalette.surface,
    borderRadius: BorderRadius.circular(AppRadius.xl),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        for (final (i, c) in children.indexed) ...[
          if (i > 0)
            Divider(
              height: 1,
              indent: AppSpace.lg + AppIcon.xl + AppSpace.md,
              color: context.appPalette.fill,
            ),
          c,
        ],
      ],
    ),
  );
}

/// Kichik ko'rsatkich qatori: ikonka, nom (+ o'zgarish), o'ngda qiymat.
class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.onTap,
    this.note,
    this.valueColor,
  });
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final VoidCallback onTap;
  final String? note;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTap + AppSpace.md),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.md,
            AppSpace.md,
          ),
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                IconBadge(icon: icon, color: color, size: AppIcon.xl),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        label,
                        style: TextStyle(
                          fontSize: AppFont.body,
                          fontWeight: FontWeight.w600,
                          color: p.text,
                        ),
                      ),
                      if (note case final n?) _Delta(n),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: box.maxWidth * 0.5),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      value,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: AppFont.titleLarge,
                        fontWeight: FontWeight.w800,
                        color: valueColor ?? p.text,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.xs),
                Icon(
                  CupertinoIcons.chevron_forward,
                  size: AppIcon.sm,
                  color: p.chevron,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
