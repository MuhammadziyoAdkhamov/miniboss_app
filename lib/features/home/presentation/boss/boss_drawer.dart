import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/finance/currency_rate.dart';
import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/date_text.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/logout.dart';
import '../../../../core/widgets/ui.dart';
import '../../../../core/theme/tokens.dart';

/// Boshliq menyusi (≡): Asosiy oyna, Sotuv tarixi, Moliya, Analitika,
/// Ishlab chiqarish va Sozlamalar. Bos daftaridagi tartib bilan.
class BossDrawer extends ConsumerWidget {
  const BossDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    void go(String path, {bool push = false}) {
      Navigator.of(context).pop(); // menyu yopiladi
      push ? context.push(path) : context.go(path);
    }

    Widget head(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.xl,
        AppSpace.lg,
        AppSpace.xl,
        AppSpace.sm,
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: AppFont.caption,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: p.muted,
        ),
      ),
    );

    Widget item(
      IconData icon,
      Color color,
      String title,
      VoidCallback onTap, {
      String? subtitle,
    }) => ListTile(
      minTileHeight: 56,
      leading: IconBadge(icon: icon, color: color, size: 36),
      title: Text(
        title,
        style: TextStyle(
          fontSize: AppFont.bodyLarge,
          fontWeight: FontWeight.w600,
          color: p.text,
        ),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              style: TextStyle(fontSize: AppFont.caption, color: p.muted),
            ),
      onTap: onTap,
    );

    final rate = ref.watch(usdRateProvider).value;
    return Drawer(
      backgroundColor: p.bg,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpace.lg),
          children: [
            item(
              CupertinoIcons.house_fill,
              AppColors.blue,
              l.menuMain,
              () => go(Routes.home),
            ),
            item(
              CupertinoIcons.bag_fill,
              AppColors.pink,
              l.menuSales,
              () => go(Routes.sales),
            ),
            head(l.menuFinance),
            item(
              CupertinoIcons.chart_bar_fill,
              AppColors.purple,
              l.financeReport,
              () => go(Routes.finance, push: true),
            ),
            item(
              CupertinoIcons.creditcard_fill,
              AppColors.green,
              l.salary,
              () => go(Routes.salary),
            ),
            item(
              CupertinoIcons.cart_fill,
              AppColors.red,
              l.expensesTitle,
              () => go(Routes.expenses),
            ),
            head(l.analytics),
            item(
              CupertinoIcons.chart_pie_fill,
              AppColors.orange,
              l.analytics,
              () => go(Routes.analytics, push: true),
            ),
            head(l.menuProduction),
            item(
              CupertinoIcons.list_bullet,
              AppColors.blue,
              l.todayWorkVolume,
              () => go(Routes.todayEntries, push: true),
            ),
            item(
              CupertinoIcons.add_circled_solid,
              AppColors.green,
              l.workWriteTitle,
              () => go(Routes.work),
            ),
            item(
              CupertinoIcons.exclamationmark_triangle_fill,
              AppColors.red,
              l.defectsTitle,
              () => go(Routes.defects, push: true),
            ),
            item(
              CupertinoIcons.doc_text_fill,
              AppColors.blue,
              l.orders,
              () => go(Routes.orders),
            ),
            item(
              CupertinoIcons.cube_box_fill,
              AppColors.orange,
              l.warehouse,
              () => go(Routes.fabric),
            ),
            head(l.menuSettings),
            item(
              Icons.checkroom,
              AppColors.teal,
              l.models,
              () => go(Routes.models),
            ),
            item(
              CupertinoIcons.person_2_fill,
              AppColors.indigo,
              l.staff,
              () => go(Routes.staff),
            ),
            item(
              CupertinoIcons.money_dollar_circle_fill,
              AppColors.green,
              l.usdRate,
              () => editUsdRate(context, ref),
              subtitle: rate == null
                  ? l.usdRateMissing
                  : l.usdRateValue(fmtNum(rate.rate)),
            ),
            item(
              CupertinoIcons.clock_fill,
              AppColors.gray,
              l.auditLog,
              () => go(Routes.audit),
            ),
            item(
              CupertinoIcons.square_arrow_right,
              AppColors.red,
              l.logout,
              () {
                Navigator.of(context).pop();
                confirmLogout(context, ref);
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Dollar kursini ko'rsatadi va qo'lda o'zgartirishga imkon beradi.
Future<void> editUsdRate(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final rate = ref.read(usdRateProvider).value;
  final text = await askText(
    context,
    title: rate == null
        ? l.usdRate
        : '${l.usdRateValue(fmtNum(rate.rate))}\n'
              '${rate.manual ? l.usdRateManual(shortDate(rate.day)) : l.usdRateCbu(shortDate(rate.day))}',
    label: l.usdRateEdit,
    initial: rate?.rate.toString() ?? '',
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
  );
  final v = Decimal.tryParse(
    (text ?? '').replaceAll(' ', '').replaceAll(',', '.'),
  );
  if (v == null || v <= Decimal.zero) return;
  try {
    await ref.read(usdRateProvider.notifier).setManual(v);
  } catch (e) {
    if (context.mounted) context.toastError(e);
  }
}
