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

/// Boshliq menyusi (≡): Asosiy oyna, Sotuv tarixi, Moliya (+ Analitika),
/// Ishlab chiqarish (+ Filiallar), Sozlamalar va Chiqish — iOS uslubidagi
/// guruhlar.
/// Bos daftaridagi tartib bilan.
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

    Widget item(
      IconData icon,
      Color color,
      String title,
      VoidCallback onTap, {
      String? subtitle,
    }) => _MenuRow(
      icon: icon,
      color: color,
      title: title,
      subtitle: subtitle,
      onTap: onTap,
    );

    final rate = ref.watch(usdRateProvider).value;
    return Drawer(
      backgroundColor: p.bg,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.md,
            AppSpace.lg,
            AppSpace.md,
            AppSpace.xl,
          ),
          children: [
            _MenuGroup(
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
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            _MenuGroup(
              title: l.menuFinance,
              children: [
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
                // Analitika moliya guruhida: bitta qatorga alohida
                // sarlavha nomini takrorlardi.
                item(
                  CupertinoIcons.chart_pie_fill,
                  AppColors.orange,
                  l.analytics,
                  () => go(Routes.analytics, push: true),
                ),
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            _MenuGroup(
              title: l.menuProduction,
              children: [
                // Filiallar: har filial bosqichlari, jarayon va to'liq tahlil.
                item(
                  CupertinoIcons.building_2_fill,
                  AppColors.indigo,
                  l.branchesTitle,
                  () => go(Routes.branches, push: true),
                ),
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
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            _MenuGroup(
              title: l.menuSettings,
              children: [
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
              ],
            ),
            const SizedBox(height: AppSpace.lg),
            _MenuGroup(
              children: [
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
          ],
        ),
      ),
    );
  }
}

/// Menyu guruhi: ixtiyoriy sarlavha va oq yaxlit karta ichida qatorlar.
class _MenuGroup extends StatelessWidget {
  const _MenuGroup({this.title, required this.children});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title case final t?)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xs,
              0,
              AppSpace.xs,
              AppSpace.sm,
            ),
            child: Text(
              t,
              style: TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w700,
                color: p.text,
              ),
            ),
          ),
        Material(
          color: p.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, c) in children.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    indent: AppSpace.md + AppIcon.xl + AppSpace.md,
                    color: p.fill,
                  ),
                c,
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Menyu qatori: rangli ikonka, nom, ixtiyoriy izoh va ›.
class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.onTap,
    this.subtitle,
  });
  final IconData icon;
  final Color color;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTap + AppSpace.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.md,
            vertical: AppSpace.sm,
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
                        fontWeight: FontWeight.w500,
                        color: p.text,
                      ),
                    ),
                    if (subtitle case final s?)
                      Text(
                        s,
                        style: TextStyle(
                          fontSize: AppFont.label,
                          color: p.muted,
                        ),
                      ),
                  ],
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
