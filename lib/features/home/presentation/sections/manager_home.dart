import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/data/branch_repository.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/sync/sync_controller.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/ui.dart';
import '../../../buyurtma/data/order_repository.dart';
import '../../../buyurtma/domain/order_models.dart';
import 'home_rows.dart';
import 'manager_section.dart';
import 'stage_chain.dart';

/// Admin bosh sahifasida tanlangan filial (null — hammasi). Sahifadan
/// chiqib qaytganda ham saqlanadi.
final homeBranchProvider = NotifierProvider<HomeBranch, int?>(HomeBranch.new);

class HomeBranch extends Notifier<int?> {
  @override
  int? build() => null;

  void select(int? branchId) => state = branchId;
}

/// Admin va boshqaruvchi bosh sahifasi, tepadan pastga: Diqqat (faqat muammo
/// bo'lsa) → filial tanlovi (faqat admin) → bugungi zanjir → ro'yxatlar →
/// katta "Ish yozish" tugmasi. Boshqaruvchi — faqat o'z filiali.
class ManagerHome extends ConsumerWidget {
  const ManagerHome({super.key, required this.admin});
  final bool admin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branchId = admin ? ref.watch(homeBranchProvider) : null;
    final blocks = <Widget>[
      ?_attention(context, ref, branchId),
      if (admin) const _BranchPicker(),
      StageChain(branchId: branchId),
      ManagerList(admin: admin, branchId: branchId),
      BigAction(
        title: context.l10n.workWriteTitle,
        icon: CupertinoIcons.pencil,
        onTap: () => context.push(Routes.work),
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, b) in blocks.indexed) ...[
          if (i > 0) const SizedBox(height: kHomeGap),
          b,
        ],
      ],
    );
  }

  /// Faqat muammo bo'lsa: rad etilgan yoki (internet yo'qligida)
  /// yuborilmagan yozuvlar, kechikkan zakazlar, tuzatilmagan brak.
  Widget? _attention(BuildContext context, WidgetRef ref, int? branchId) {
    final l = context.l10n;
    final p = context.appPalette;
    final sync = ref.watch(syncProvider);
    final unsent = sync.online ? 0 : sync.pendingCount;
    final today = tashkentToday();
    // Zakazlar faqat adminda (boshqaruvchida — pastki tabda, o'zi ko'radi).
    final overdue = admin
        ? (ref.watch(ordersProvider).value ?? const <Order>[])
              .where(
                (o) =>
                    (o.status == OrderStatus.jarayonda ||
                        o.status == OrderStatus.yangi) &&
                    o.isOverdue(today) &&
                    (branchId == null || o.branchId == branchId),
              )
              .length
        : 0;
    final defects = openDefects(ref, branchId: branchId);
    GroupRow row(String title, VoidCallback onTap) => GroupRow(
      icon: CupertinoIcons.exclamationmark_triangle_fill,
      iconColor: p.danger,
      title: title,
      onTap: onTap,
    );
    final rows = [
      if (sync.rejectedCount > 0)
        row(
          l.rejectedBanner(sync.rejectedCount),
          () => context.push(Routes.outbox),
        ),
      if (unsent > 0)
        row(l.unsentEntries(unsent), () => context.push(Routes.outbox)),
      if (overdue > 0)
        row(l.overdueOrders(overdue), () => context.go(Routes.orders)),
      if (defects > 0)
        row(l.openDefectsCount(defects), () => context.push(Routes.defects)),
    ];
    if (rows.isEmpty) return null;
    return GroupSection(title: l.attention, children: rows);
  }
}

/// Filial tanlovi: Hammasi · 1-filial · 2-filial … (filial bitta bo'lsa
/// ko'rsatilmaydi).
class _BranchPicker extends ConsumerWidget {
  const _BranchPicker();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    if (branches.length < 2) return const SizedBox.shrink();
    return ChoiceGroup<int?>(
      choices: [
        Choice<int?>(null, context.l10n.all),
        for (final b in branches)
          Choice<int?>(b.id, branchName(context, b.id, branches)),
      ],
      value: ref.watch(homeBranchProvider),
      onChanged: ref.read(homeBranchProvider.notifier).select,
    );
  }
}
