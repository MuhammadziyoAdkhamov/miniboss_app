import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/branch_repository.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/ui.dart';
import '../../../ish_yozish/data/work_repository.dart';
import 'home_rows.dart';

/// Boshqaruvchi qaysi filialda ishlashi (sarlavha ostida belgi).
class BranchBadge extends ConsumerWidget {
  const BranchBadge({super.key, required this.branch});
  final int branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Align(
    alignment: Alignment.centerLeft,
    child: Pill(
      branchName(context, branch, ref.watch(branchesProvider).value),
      icon: CupertinoIcons.building_2_fill,
    ),
  );
}

/// Admin va boshqaruvchi bir xil ishlaydi: yozuvlar, bo'limlar, xodimlar,
/// modellar, mato ombori, bozorlik. Admin hamma filialni, boshqaruvchi o'z
/// filialini ko'radi (server cheklaydi).
class ManagerList extends ConsumerWidget {
  const ManagerList({super.key, required this.admin});
  final bool admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final written = ref.watch(writtenTodayProvider).value;
    return GroupSection(
      children: [
        GroupRow(
          icon: CupertinoIcons.checkmark_alt_circle_fill,
          iconColor: AppColors.green,
          title: admin ? l.todayWorkVolume : l.todayWritten,
          subtitle: written == null || written.count == 0
              ? null
              : l.entriesSummary(written.count, written.total),
          onTap: () => context.push(Routes.todayEntries),
        ),
        GroupRow(
          icon: CupertinoIcons.exclamationmark_triangle_fill,
          iconColor: AppColors.red,
          title: l.defectsTitle,
          onTap: () => context.push(Routes.defects),
        ),
        GroupRow(
          icon: CupertinoIcons.person_2_fill,
          iconColor: AppColors.indigo,
          title: l.staff,
          onTap: () => context.push(Routes.staff),
        ),
        GroupRow(
          icon: CupertinoIcons.chart_bar_alt_fill,
          iconColor: AppColors.purple,
          title: l.analytics,
          onTap: () => context.push(Routes.analytics),
        ),
        GroupRow(
          icon: CupertinoIcons.clock_fill,
          iconColor: AppColors.green,
          title: l.history,
          subtitle: l.historySubtitle,
          onTap: () => context.push(Routes.history),
        ),
        GroupRow(
          icon: Icons.checkroom,
          iconColor: AppColors.teal,
          title: l.models,
          onTap: () => context.go(Routes.models),
        ),
        // Boshqaruvchida zakazlar pastki tabda turadi.
        if (admin) ordersRow(context, ref),
        fabricRow(context, ref),
        expensesRow(context, ref),
      ],
    );
  }
}
