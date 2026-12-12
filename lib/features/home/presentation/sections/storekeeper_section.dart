import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/ui.dart';
import '../../../xarajat/data/expense_repository.dart';
import '../../../xarajat/domain/expense_models.dart';
import '../../../xarajat/presentation/expenses_screen.dart';
import 'home_rows.dart';

String _two(int n) => n.toString().padLeft(2, '0');

/// Omborchi: tepada bugungi bozorlik jami, keyin daftardagidek jadval,
/// mato ombori va pastda (bosh barmoq yetadigan joyda) "Xarajat yozish".
class StorekeeperSection extends ConsumerWidget {
  const StorekeeperSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kHomeGap,
      children: [
        const _TodayPurchases(),
        const _RecentPurchases(),
        GroupSection(children: [fabricRow(context, ref)]),
        AppButton(
          label: context.l10n.addPurchase,
          icon: CupertinoIcons.cart_badge_plus,
          onPressed: () => openExpenseForm(context),
        ),
      ],
    );
  }
}

/// Bugungi bozorlik: katta summa, xaridlar soni, sana-vaqt (avto).
class _TodayPurchases extends ConsumerWidget {
  const _TodayPurchases();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Haftalik ro'yxat jadval bilan bir xil — bugungisi undan ajratiladi.
    final today = tashkentToday();
    final list = ref
        .watch(expensesProvider(ExpensePeriod.week))
        .value
        ?.where((e) => e.date == today)
        .toList();
    final active = list?.where((e) => !e.cancelled).length ?? 0;
    final p = context.appPalette;
    final l = context.l10n;
    final n = tashkentNow();
    return AppCard(
      onTap: () => context.go(Routes.expenses),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const IconBadge(
                icon: CupertinoIcons.cart_fill,
                color: AppColors.blue,
                size: kMinTap - AppSpace.sm,
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Text(
                  l.todayPurchasesTitle,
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
          const SizedBox(height: AppSpace.md),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              list == null ? '—' : somText(context, expenseTotal(list)),
              maxLines: 1,
              style: TextStyle(
                fontSize: AppFont.display,
                fontWeight: FontWeight.w800,
                color: p.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            '${l.purchasesCountToday(active)} · ${shortDate(n)} '
            '${_two(n.hour)}:${_two(n.minute)}',
            style: TextStyle(fontSize: AppFont.label, color: p.muted),
          ),
        ],
      ),
    );
  }
}

/// Daftardagidek jadval — Sana/Vaqt · Nomi · Soni · Narxi (oxirgi 10 ta).
class _RecentPurchases extends ConsumerWidget {
  const _RecentPurchases();

  static String _when(Expense e) {
    final day = shortDate(e.stamp).substring(0, 5);
    final t = e.createdAt;
    return t == null ? day : '$day\n${_two(t.hour)}:${_two(t.minute)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(expensesProvider(ExpensePeriod.week));
    final p = context.appPalette;
    final list = [...?async.value]..sort((a, b) => b.stamp.compareTo(a.stamp));
    final head = TextStyle(
      fontSize: AppFont.caption,
      fontWeight: FontWeight.w600,
      color: p.muted,
    );
    final cell = TextStyle(fontSize: AppFont.label, color: p.text);
    Widget pad(Widget c) => Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.sm,
        vertical: AppSpace.md,
      ),
      child: c,
    );
    final Widget body;
    if (!async.hasValue) {
      body = GroupSection(
        children: [
          if (async.hasError)
            homeErrorRow(
              context,
              async.error!,
              () => ref.invalidate(expensesProvider(ExpensePeriod.week)),
            )
          else
            GroupRow(title: l.loading),
        ],
      );
    } else if (list.isEmpty) {
      body = GroupSection(children: [GroupRow(title: l.whNoRows)]);
    } else {
      body = Container(
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        clipBehavior: Clip.antiAlias,
        child: Table(
          columnWidths: const {
            0: IntrinsicColumnWidth(),
            1: FlexColumnWidth(3),
            2: FlexColumnWidth(2),
            3: IntrinsicColumnWidth(),
          },
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          border: TableBorder(
            horizontalInside: BorderSide(color: p.muted.withValues(alpha: .2)),
          ),
          children: [
            TableRow(
              children: [
                pad(Text(l.whColDate, style: head)),
                pad(Text(l.whColName, style: head)),
                pad(Text(l.whColQty, style: head)),
                pad(Text(l.whColPrice, style: head)),
              ],
            ),
            for (final e in list.take(10))
              TableRow(
                children: [
                  pad(Text(_when(e), style: cell.copyWith(color: p.muted))),
                  pad(
                    Text(
                      e.name,
                      style: cell.copyWith(
                        fontWeight: FontWeight.w600,
                        decoration: e.cancelled
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  pad(
                    Text(
                      e.qty ?? e.note ?? '',
                      style: cell.copyWith(color: p.muted),
                    ),
                  ),
                  pad(
                    Text(
                      somText(context, e.amount),
                      style: cell.copyWith(
                        fontWeight: FontWeight.w700,
                        color: e.cancelled ? p.muted : p.accent,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [HomeHeading(l.whInOut), body],
    );
  }
}
