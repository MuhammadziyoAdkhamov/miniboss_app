part of '../boss_overview.dart';

/// Pul bloki: eng kattasi foyda, keyin tushum va chiqim, so'ng pul oqimi.
/// Bitta so'rov (masalan, qarzlar) xato bersa, blok yo'qolmaydi: faqat
/// shu qismga bog'liq son "—" bo'ladi va nima yuklanmagani yoziladi.
/// Hammasi xato bo'lsa — xato faqat shu blokda, "Qayta urinish" bilan.
class _MoneyBlock extends ConsumerWidget {
  const _MoneyBlock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final prev = ref.watch(previousSalesProvider).value;
    String money(Decimal? v) => v == null ? '—' : somText(context, v.round());
    return AsyncValueView(
      value: ref.watch(financeProvider),
      onRetry: () => ref.invalidate(financeProvider),
      builder: (s) {
        final profit = s.profitOrNull;
        final income = s.incomeOrNull;
        final cash = s.cashNetOrNull;
        final loss = profit != null && profit < Decimal.zero;
        // Pul bloki sonlariga ta'sir qiladigan, lekin kelmagan qismlar.
        final missing = {...s.profitMissing, ...s.cashMissing};
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _ProfitCard(
              label: l.profit,
              value: money(profit),
              color: profit == null
                  ? p.muted
                  : loss
                  ? p.danger
                  : p.success,
              hint: s.profitMissing.isNotEmpty
                  ? financeMissingText(context, s.profitMissing)
                  : s.report == null
                  ? l.profitHint
                  : l.profitHintExact,
              hintColor: s.profitMissing.isEmpty ? null : p.danger,
              onTap: () => context.push(Routes.finance),
            ),
            const SizedBox(height: AppSpace.md),
            _MoneyPair(
              left: _MoneyCard(
                label: l.income,
                value: money(income),
                note: prev == null || income == null
                    ? null
                    : percentChange(income.toDouble(), prev.income.toDouble()),
                color: p.success,
                onTap: () => context.push(Routes.finance),
              ),
              right: _MoneyCard(
                label: l.expense,
                value: money(s.expenseOrNull),
                color: p.danger,
                onTap: () => context.push(Routes.finance),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            _StatGroup(
              children: [
                _StatRow(
                  icon: CupertinoIcons.arrow_right_arrow_left,
                  color: cash != null && cash < Decimal.zero
                      ? p.danger
                      : AppColors.teal,
                  label: l.cashFlow,
                  value: money(cash),
                  valueColor: cash != null && cash < Decimal.zero
                      ? p.danger
                      : null,
                  onTap: () => context.push(Routes.finance),
                ),
              ],
            ),
            if (s.unpricedSales > 0)
              _Footnote(l.unpricedSalesWarn(s.unpricedSales), color: p.danger),
            if (missing.isNotEmpty)
              _MissingLine(
                parts: missing,
                onRetry: () => ref.invalidate(financeProvider),
              ),
          ],
        );
      },
    );
  }
}

/// Bitta filial puli: shu filial sotuvlari, ularning tannarxi va xarajatlari
/// (serverda hisoblanadi, /hisobotlar/foyda?filial_id=). Xato — faqat shu
/// blokda.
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
    this.hintColor,
  });
  final String label;
  final String value;
  final Color color;
  final String hint;
  final VoidCallback onTap;

  /// Izoh rangi (qism yuklanmaganda — qizil).
  final Color? hintColor;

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
                style: TextStyle(
                  fontSize: AppFont.caption,
                  color: hintColor ?? p.muted,
                ),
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
    this.subtitle,
    this.valueColor,
    this.stacked = false,
  });
  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final VoidCallback onTap;
  final String? note;

  /// Nom ostidagi kulrang izoh (masalan, sotuv summasi, davr).
  final String? subtitle;
  final Color? valueColor;

  /// Qiymat nom ostida, katta (uzun summa va uzun nom bir qatorga
  /// sig'maganda — nom torayib qolmaydi).
  final bool stacked;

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
                      if (stacked)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            value,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: AppFont.titleLarge,
                              fontWeight: FontWeight.w800,
                              color: valueColor ?? p.text,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      if (subtitle case final t?)
                        Text(
                          t,
                          style: TextStyle(
                            fontSize: AppFont.caption,
                            color: p.muted,
                          ),
                        ),
                      if (note case final n?) _Delta(n),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
                if (!stacked)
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
