import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/branch_repository.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/ui.dart';
import '../../../brak/data/defect_repository.dart';
import '../../../ish_yozish/data/work_repository.dart';
import '../../../ish_yozish/domain/work_models.dart';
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

/// Bo'lim id → filial (filial bo'yicha saralash uchun).
Map<int, int?> departmentBranches(WidgetRef ref) => {
  for (final d in ref.watch(departmentsProvider).value ?? const <Department>[])
    d.id: d.branchId,
};

/// Tuzatilmagan brak soni (dona). [branchId] — faqat shu filial bo'limlari.
int openDefects(WidgetRef ref, {int? branchId}) {
  final list = ref.watch(defectEntriesProvider).value ?? const <WorkEntry>[];
  final branches = branchId == null ? null : departmentBranches(ref);
  return list
      .where((e) => branches == null || branches[e.departmentId] == branchId)
      .fold(0, (a, e) => a + e.defects);
}

/// Admin va boshqaruvchi bir xil ishlaydi. Tepada kunlik ishlar (bugungi
/// yozuvlar, braklar, zakazlar, ombor), alohida guruhda sozlamalar
/// (modellar, xodimlar, tahlil, tarix). Admin hamma filialni (yoki
/// tanlanganini), boshqaruvchi o'z filialini ko'radi (server cheklaydi).
class ManagerList extends ConsumerWidget {
  const ManagerList({super.key, required this.admin, this.branchId});
  final bool admin;

  /// Admin tanlagan filial (null — hammasi).
  final int? branchId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final written = ref.watch(writtenTodayProvider).value;
    // Faqat yozuvlar soni: bosqichlar donasi qo'shilmaydi (har bosqich
    // zanjir plitkasida alohida).
    final branches = branchId == null ? null : departmentBranches(ref);
    final count = written == null
        ? 0
        : branches == null
        ? written.count
        : written.entries
              .where((e) => branches[e.departmentId] == branchId)
              .length;
    final defects = openDefects(ref, branchId: branchId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupSection(
          children: [
            GroupRow(
              icon: CupertinoIcons.checkmark_alt_circle_fill,
              iconColor: AppColors.green,
              title: admin ? l.todayWorkVolume : l.todayWritten,
              value: count == 0 ? null : l.entriesCount(count),
              onTap: () => context.push(Routes.todayEntries),
            ),
            GroupRow(
              icon: CupertinoIcons.exclamationmark_triangle_fill,
              iconColor: AppColors.red,
              title: l.defectsTitle,
              value: defects == 0 ? null : l.pcsShort(defects),
              valueColor: p.danger,
              onTap: () => context.push(Routes.defects),
            ),
            // Boshqaruvchida zakazlar pastki tabda, adminda bozorlik pastki
            // tabda turadi (takrorlanmaydi).
            if (admin) ordersRow(context, ref),
            fabricRow(context, ref),
            if (!admin) expensesRow(context, ref),
          ],
        ),
        const SizedBox(height: kHomeGap),
        GroupSection(
          children: [
            GroupRow(
              icon: Icons.checkroom,
              iconColor: AppColors.teal,
              title: l.models,
              onTap: () => context.go(Routes.models),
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
          ],
        ),
      ],
    );
  }
}
