import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/branch_repository.dart';
import '../../../../core/network/api_mode.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/ui.dart';
import '../../../ish_yozish/data/work_repository.dart';
import '../../../ish_yozish/domain/work_models.dart';
import '../../../oylik/data/salary_repository.dart';
import '../../../oylik/domain/salary_models.dart';
import '../../../xodimlar/data/staff_repository.dart';
import 'home_rows.dart';

typedef _BranchDepartmentTotal = ({
  Department department,
  int total,
  bool stale,
});

/// Filialning bugungi bo'lim hisoblari. Serverda bo'lim filiali
/// (`filial_id`) aniq — faqat shu filial bo'limlari olinadi (ishchida filial
/// kelmaydi, uni hisobga olib bo'lmaydi). Demo'da filial ishchida.
List<_BranchDepartmentTotal> _branchDepartmentTotals(
  int branchId,
  List<DepartmentDay> days, {
  required bool api,
  List<WorkEntry>? entries,
}) {
  final date = tashkentToday();
  final rows = <_BranchDepartmentTotal>[];
  for (final day in days) {
    if (api) {
      if (day.department.branchId != branchId) continue;
      rows.add((
        department: day.department,
        // Tarkib qo'shilmaydi, "Jarayonda" ish sanalmaydi.
        total: entries == null
            ? day.total
            : setCount(
                entries.where(
                  (e) =>
                      e.departmentId == day.department.id &&
                      e.date == date &&
                      !e.inProgress,
                ),
              ),
        stale: day.stale,
      ));
    } else {
      final total = day.workers
          .where((w) => w.worker.branch == branchId)
          .fold<int>(0, (sum, w) => sum + w.quantity);
      if (total > 0) {
        rows.add((department: day.department, total: total, stale: false));
      }
    }
  }
  return rows;
}

/// Bo'lim qatorlari uch bosqich bo'yicha (asosiy bo'lim boshida).
Map<StageKind, List<_BranchDepartmentTotal>> _rowsByStage(
  List<_BranchDepartmentTotal> rows,
) {
  final groups = departmentsByStage([for (final r in rows) r.department]);
  final byId = {for (final r in rows) r.department.id: r};
  return {
    for (final kind in StageKind.values)
      kind: [for (final d in groups[kind]!) byId[d.id]!],
  };
}

String _stageTitle(BuildContext context, StageKind kind) => switch (kind) {
  StageKind.cutting => context.l10n.stageBichuv,
  StageKind.sewing => context.l10n.stageTikuv,
  StageKind.packaging => context.l10n.stageUpakovka,
};

/// Filiallar kesimi: har filial kartasida Bichuv / Tikuv / Upakovka alohida
/// (bosqichlar yig'indisi ko'rsatilmaydi). Karta bosilsa — bo'limlar hisoboti.
class BranchDashboard extends ConsumerWidget {
  const BranchDashboard({super.key, this.salary = true});

  /// Filial kartasida "Oylik" tugmasi (faqat bos; serverda adminga yopiq).
  final bool salary;

  static const _colors = [
    AppColors.blue,
    AppColors.purple,
    AppColors.teal,
    AppColors.orange,
    AppColors.pink,
    AppColors.indigo,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final branches = ref.watch(branchesProvider);
    final days = ref.watch(allDepartmentDaysProvider);
    final api = ref.watch(apiModeProvider);
    final entries = ref.watch(allEntriesProvider).value;
    final periods = salary
        ? ref.watch(periodsProvider).value ?? const <SalaryPeriod>[]
        : const <SalaryPeriod>[];
    final today = tashkentToday();
    // Oylik sahifasi bilan bir xil davr: bugun ichida bo'lgani, bo'lmasa
    // yopilmagan birinchisi, bo'lmasa oxirgisi.
    final currentPeriod =
        periods
            .where((p) => !today.isBefore(p.start) && !today.isAfter(p.end))
            .firstOrNull ??
        periods.where((p) => !p.closed).firstOrNull ??
        periods.firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HomeHeading(l.byBranches),
        AsyncValueView(
          value: branches,
          onRetry: () => ref.invalidate(branchesProvider),
          builder: (list) {
            if (list.isEmpty) return const EmptyState();
            return AsyncValueView(
              value: days,
              onRetry: () => ref.invalidate(allDepartmentDaysProvider),
              builder: (departmentDays) => LayoutBuilder(
                builder: (context, constraints) {
                  final width = constraints.maxWidth >= 600
                      ? (constraints.maxWidth - AppSpace.md) / 2
                      : constraints.maxWidth;
                  return Wrap(
                    spacing: AppSpace.md,
                    runSpacing: AppSpace.md,
                    children: [
                      for (var i = 0; i < list.length; i++)
                        SizedBox(
                          // Yaxlitlash xatosi kartani keyingi qatorga
                          // tushirmasin.
                          width: width - 0.01,
                          child: _BranchCard(
                            branch: list[i],
                            branches: list,
                            color: _colors[i % _colors.length],
                            rows: _branchDepartmentTotals(
                              entries: entries,
                              list[i].id,
                              departmentDays,
                              api: api,
                            ),
                            salaryPeriod: currentPeriod,
                            salary: salary,
                          ),
                        ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }
}

class _BranchCard extends StatelessWidget {
  const _BranchCard({
    required this.branch,
    required this.branches,
    required this.color,
    required this.rows,
    required this.salaryPeriod,
    required this.salary,
  });

  final Branch branch;
  final List<Branch> branches;
  final Color color;
  final List<_BranchDepartmentTotal> rows;
  final SalaryPeriod? salaryPeriod;
  final bool salary;

  /// Asosiy bosqich bo'limining bugungi soni. [departmentsByStage] asosiy
  /// bo'limni guruh boshiga qo'yadi — faqat o'sha olinadi, guruh
  /// yig'ilmaydi. Asosiy bo'lim bo'lmasa — 0.
  String _stageValue(
    StageKind kind,
    Map<StageKind, List<_BranchDepartmentTotal>> byStage,
    Map<StageKind, Department> mains,
  ) {
    final row = byStage[kind]!.firstOrNull;
    if (row == null || row.department.id != mains[kind]?.id) return '0';
    return row.stale ? '—' : fmtNum(row.total);
  }

  void _openReport(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) =>
        _BranchReportSheet(branch: branch, branches: branches, rows: rows),
  );

  void _openSalary(BuildContext context) {
    final period = salaryPeriod;
    if (period == null) {
      context.go(Routes.salary);
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _BranchSalarySheet(
        branch: branch,
        branches: branches,
        period: period,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final byStage = _rowsByStage(rows);
    final mains = mainStages([for (final r in rows) r.department]);
    return AppCard(
      onTap: () => _openReport(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconBadge(
                icon: CupertinoIcons.building_2_fill,
                color: color,
                size: kMinTap - AppSpace.sm,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  branchName(context, branch.id, branches),
                  maxLines: 2,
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
          const SizedBox(height: AppSpace.lg),
          // Uch katak bir xil balandlikda (nomi kichraygan katak ham).
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, kind) in StageKind.values.indexed) ...[
                  if (i > 0) const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.xs,
                        vertical: AppSpace.md,
                      ),
                      decoration: BoxDecoration(
                        color: p.surface2,
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Bosqich nomi kesilmasin ("Upakov…"): sig'masa
                          // biroz kichrayadi.
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _stageTitle(context, kind),
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: AppFont.caption,
                                fontWeight: FontWeight.w600,
                                color: p.muted,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpace.xs),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _stageValue(kind, byStage, mains),
                              maxLines: 1,
                              style: TextStyle(
                                fontSize: AppFont.headline,
                                fontWeight: FontWeight.w800,
                                color: p.text,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (salary) ...[
            const SizedBox(height: AppSpace.md),
            AppButton(
              label: l.salary,
              icon: CupertinoIcons.creditcard,
              kind: AppButtonKind.secondary,
              onPressed: () => _openSalary(context),
            ),
          ],
        ],
      ),
    );
  }
}

class _BranchReportSheet extends StatelessWidget {
  const _BranchReportSheet({
    required this.branch,
    required this.branches,
    required this.rows,
  });

  final Branch branch;
  final List<Branch> branches;
  final List<_BranchDepartmentTotal> rows;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final byStage = _rowsByStage(rows);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.sm,
          AppSpace.lg,
          AppSpace.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            _SheetTitle(
              title: branchName(context, branch.id, branches),
              subtitle: '${l.today} · ${l.homeDepartments}',
            ),
            if (rows.isEmpty)
              const EmptyState()
            else
              for (final kind in StageKind.values)
                if (byStage[kind]!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpace.lg),
                    child: GroupSection(
                      title: _stageTitle(context, kind),
                      children: [
                        for (final row in byStage[kind]!)
                          GroupRow(
                            title: context.tr(row.department.baseName),
                            value: row.stale ? '—' : l.pcsShort(row.total),
                            onTap: () {
                              final router = GoRouter.of(context);
                              Navigator.of(context).pop();
                              router.push(Routes.stage(row.department.id));
                            },
                          ),
                      ],
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

class _BranchSalarySheet extends ConsumerWidget {
  const _BranchSalarySheet({
    required this.branch,
    required this.branches,
    required this.period,
  });

  final Branch branch;
  final List<Branch> branches;
  final SalaryPeriod period;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final staff = ref.watch(staffProvider);
    final report = ref.watch(salaryReportProvider(period.id));
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.sm,
          AppSpace.lg,
          AppSpace.xl,
        ),
        child: AsyncValueView(
          value: staff,
          onRetry: () => ref.invalidate(staffProvider),
          builder: (members) => AsyncValueView(
            value: report,
            onRetry: () => ref.invalidate(salaryReportProvider(period.id)),
            builder: (data) {
              final ids = {
                for (final member in members)
                  if (member.branch == branch.id) member.id,
              };
              final rows = data.rows
                  .where((row) => ids.contains(row.workerId))
                  .toList();
              final earned = rows.fold<Decimal>(
                Decimal.zero,
                (sum, row) => sum + row.total,
              );
              final paid = rows.fold<Decimal>(
                Decimal.zero,
                (sum, row) => sum + row.paid,
              );
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SheetTitle(
                      title:
                          '${branchName(context, branch.id, branches)} · '
                          '${l.salary}',
                      subtitle: rangeLabel(context, period.start, period.end),
                    ),
                    GroupSection(
                      children: [
                        GroupRow(
                          title: l.earned,
                          value: somText(context, earned),
                        ),
                        GroupRow(
                          title: l.paidLabel,
                          value: somText(context, paid),
                        ),
                        GroupRow(
                          title: l.balanceLabel,
                          value: somText(context, earned - paid),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.lg),
                    if (rows.isEmpty)
                      const EmptyState()
                    else
                      GroupSection(
                        children: [
                          for (final row in rows)
                            GroupRow(
                              title: context.tr(row.fio),
                              subtitle: l.pcs(row.pieces),
                              value: somText(context, row.total),
                            ),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Pastki oyna sarlavhasi: katta nom va kulrang izoh.
class _SheetTitle extends StatelessWidget {
  const _SheetTitle({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpace.lg),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: AppFont.titleLarge,
            fontWeight: FontWeight.w700,
            color: context.appPalette.text,
          ),
        ),
        const SizedBox(height: AppSpace.xs),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: AppFont.label,
            color: context.appPalette.muted,
          ),
        ),
      ],
    ),
  );
}
