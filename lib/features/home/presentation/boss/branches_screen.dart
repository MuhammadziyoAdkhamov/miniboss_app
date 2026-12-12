part of '../boss_overview.dart';

/// "Filiallar" (bos ≡ menyusi → Ishlab chiqarish): har filial kartasida
/// tanlangan davrdagi Bichuv / Tikuv / Upakovka alohida, ostida hozirgi
/// jarayon (qaysi model qaysi bosqichda). Karta bosilsa — filial sahifasi.
class BranchesScreen extends ConsumerWidget {
  const BranchesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppShell(
    title: context.l10n.branchesTitle,
    activePath: Routes.branches,
    child: PageList(
      spacing: AppSpace.xl,
      onRefresh: () {
        ref.invalidate(branchesProvider);
        ref.invalidate(departmentsProvider);
        ref.invalidate(processProvider);
      },
      children: const [_PeriodPicker(), _BranchTable(), _Process(branch: null)],
    ),
  );
}

/// Bitta filial tahlili: davr, shu filial puli (foyda/tushum/chiqim),
/// ishlab chiqarish (har bosqich alohida va bo'limlar), hozirgi jarayon,
/// sotuv va mato ombori, xodimlar va oylik.
class BranchScreen extends ConsumerWidget {
  const BranchScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    return AppShell(
      title: branchName(context, id, branches),
      activePath: Routes.branches,
      child: PageList(
        spacing: AppSpace.xl,
        onRefresh: () {
          ref.invalidate(profitReportProvider(id));
          ref.invalidate(processProvider);
          ref.invalidate(fabricsProvider);
          ref.invalidate(staffProvider);
          ref.invalidate(periodsProvider);
          ref.invalidate(salaryReportProvider);
        },
        children: [
          const _PeriodPicker(),
          _BranchReport(branch: id, full: true),
        ],
      ),
    );
  }
}

/// Filial bo'limlari tartib bilan. Bosh sahifada filial tanlanganda
/// ([full] = false) — pul, ishlab chiqarish va sotuv; filial sahifasida
/// qo'shimcha bo'limlar ro'yxati, jarayon, xodimlar va oylik.
class _BranchReport extends StatelessWidget {
  const _BranchReport({required this.branch, required this.full});
  final int branch;
  final bool full;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SectionTitle(context.l10n.moneyTitle),
      _BranchMoney(branch: branch),
      const SizedBox(height: AppSpace.xl),
      _ProductionStages(branch: branch, departments: full),
      if (full) ...[
        const SizedBox(height: AppSpace.xl),
        _Process(branch: branch),
      ],
      const SizedBox(height: AppSpace.xl),
      _BranchSales(branch: branch),
      if (full) ...[
        const SizedBox(height: AppSpace.xl),
        _BranchStaff(branch: branch),
      ],
    ],
  );
}

/// Filial sotuvi (server foyda hisobidan: sotilgan dona va tushum) va shu
/// filial mato ombori.
class _BranchSales extends ConsumerWidget {
  const _BranchSales({required this.branch});
  final int branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final report = ref.watch(profitReportProvider(branch));
    final r = report.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(l.salesAndStock),
        _StatGroup(
          children: [
            _StatRow(
              icon: CupertinoIcons.bag_fill,
              color: AppColors.pink,
              label: l.kpiSold,
              // Demo'da (serversiz) foyda hisobi yo'q — "—".
              value: _asyncText(
                report,
                (r) => r == null ? '—' : l.pcsShort(r.soldParts),
              ),
              subtitle: r == null ? null : somText(context, r.income.round()),
              onTap: () => context.go(Routes.sales),
            ),
            _fabricRow(context, ref.watch(fabricsProvider), branch),
          ],
        ),
      ],
    );
  }
}

/// Filial xodimlari soni va hozirgi oylik davridagi hisob: hisoblangan,
/// to'langan, berilishi kerak (faqat shu filial xodimlari).
class _BranchStaff extends ConsumerWidget {
  const _BranchStaff({required this.branch});
  final int branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final current = _currentPeriod(
      ref.watch(periodsProvider).value ?? const [],
    );
    final report = current == null
        ? null
        : ref.watch(salaryReportProvider(current.id)).value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(l.staffAndSalary),
        AsyncValueView(
          value: ref.watch(staffProvider),
          onRetry: () => ref.invalidate(staffProvider),
          builder: (members) {
            // Oylik — filialning hamma xodimi (davr ichida bloklangan
            // ham, ishlagan haqi bor); son — faqat faollari.
            final ids = {
              for (final m in members)
                if (m.branch == branch) m.id,
            };
            final active = members
                .where((m) => m.branch == branch && m.active)
                .length;
            final rows = [
              for (final row in report?.rows ?? const <SalaryRow>[])
                if (ids.contains(row.workerId)) row,
            ];
            final earned = rows.fold(Decimal.zero, (a, r) => a + r.total);
            final paid = rows.fold(Decimal.zero, (a, r) => a + r.paid);
            return GroupSection(
              children: [
                GroupRow(
                  icon: CupertinoIcons.person_2_fill,
                  iconColor: AppColors.indigo,
                  title: l.staff,
                  value: fmtNum(active),
                  onTap: () => context.go(Routes.staff),
                ),
                if (current != null && report != null) ...[
                  GroupRow(
                    title: l.earned,
                    subtitle: rangeLabel(context, current.start, current.end),
                    value: somText(context, earned.round()),
                  ),
                  GroupRow(
                    title: l.paidLabel,
                    value: somText(context, paid.round()),
                  ),
                  GroupRow(
                    title: l.balanceLabel,
                    value: somText(context, (earned - paid).round()),
                    onTap: () => context.go(Routes.salary),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
