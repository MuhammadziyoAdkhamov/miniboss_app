import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/auth/role.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/ios_kit.dart';
import '../../../data/repositories.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/tokens.dart';
import '../../payroll/data/payroll_providers.dart';
import '../../production/data/production_repository.dart';
import '../../production/domain/production.dart';
import '../../sales/sales_providers.dart';

int _int(Object? v) =>
    v is num ? v.round() : (num.tryParse('${v ?? ''}') ?? 0).round();

/// Bugungi umumiy ko'rsatkichlar (`/stats/overview`, bugun).
final todayOverviewProvider = FutureProvider.autoDispose<Map<String, dynamic>>((
  ref,
) async {
  final day = apiDate(today());
  final r = await ref.watch(statsRepositoryProvider).get('overview', {
    'filial_id': ref.watch(selectedFilialProvider),
    'from': day,
    'to': day,
  });
  return r is Map<String, dynamic> ? r : const {};
});

/// Har filial bo'yicha bo'limlar xulosasi (bugun).
final _byFilialProvider =
    FutureProvider.autoDispose<Map<int, List<StageSummary>>>((ref) async {
      // Bo'limlar yangilansa (ish yozilsa, pastga tortilsa) bu ham yangilansin.
      ref.watch(stageSummariesProvider);
      final filials = await ref.watch(filialsProvider.future);
      final repo = ref.watch(productionRepositoryProvider);
      final out = <int, List<StageSummary>>{};
      await Future.wait([
        for (final f in filials)
          repo.stages(filialId: f.id).then((v) => out[f.id] = v),
      ]);
      return out;
    });

/// Filial menejerlari ismi (kartochkada ko'rsatish uchun).
final _managersProvider = FutureProvider.autoDispose<Map<int, String>>((
  ref,
) async {
  final page = await ref.watch(usersRepositoryProvider).list({'limit': 200});
  final out = <int, String>{};
  for (final u in page.items) {
    final f = u.filialId;
    if (f == null || !u.isActive) continue;
    if (u.role == Role.assistantManager ||
        (u.role == Role.headManager && !out.containsKey(f))) {
      out[f] = u.fullName;
    }
  }
  return out;
});

/// Boshliqning "Asosiy" ekrani: bitta ekranda, katta sonlar, kam yozuv.
/// To'rtta son: tushum, bugun tayyor, ish haqi qoldig'i, ombor. Qolgani
/// pastki tugmalar ichida.
/// Yuklanmagan son "…" bo'lib turadi: 0 bilan adashtirilmasin.
///
/// Managerlarda [showRevenue] `false`: tushum o'rnida ochiq ishlar soni.
class BossDashboard extends ConsumerWidget {
  const BossDashboard({super.key, this.showRevenue = true});

  final bool showRevenue;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(todayOverviewProvider);
    ref.invalidate(openBatchCountProvider);
    ref.invalidate(finishedStockProvider);
    ref.invalidate(payrollMonthProvider);
    refreshProduction(ref);
    await ref.read(finishedStockProvider.future).then((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.appPalette;
    // Manager tushum so'rovini yubormaydi.
    final overview = showRevenue ? ref.watch(todayOverviewProvider) : null;
    final open = showRevenue ? null : ref.watch(openBatchCountProvider);
    final stagesV = ref.watch(stageSummariesProvider);
    final stockV = ref.watch(finishedStockProvider);
    final payroll = ref.watch(
      payrollMonthProvider((
        apiMonth(today()),
        ref.watch(selectedFilialProvider),
      )),
    );
    final o = overview?.value;
    final stages = stagesV.value;
    final stock = stockV.value;
    final rows = payroll.value?.rows;
    // Son kelmadi: internet yoki server xatosi. Cheksiz "…" turmasin.
    final failed = [
      overview,
      open,
      stagesV,
      stockV,
      payroll,
    ].any((v) => v != null && v.hasError && !v.hasValue);

    final left = rows?.fold(0, (a, r) => a + r.closingUzs);
    final paid = rows?.fold(0, (a, r) => a + r.paidUzs + r.advancesUzs) ?? 0;
    // Jami berilishi kerak bo'lgan = berilgani + qolgani.
    final due = paid + (left ?? 0);
    final percent = due <= 0 ? 0.0 : (paid / due * 100).clamp(0, 100);
    final stockQty = stock?.fold(0, (a, r) => a + r.qty);

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          if (failed) ...[
            _LoadFailed(onRetry: () => _refresh(ref)),
            const SizedBox(height: AppSpace.md),
          ],
          if (showRevenue) ...[
            _Tile(
              label: 'Bugungi tushum',
              value: o == null
                  ? _pending(overview)
                  : formatSum(_int(o['revenue_uzs'])),
              big: true,
              onTap: () => context.go(AppSection.sales.path),
              trailing: o == null
                  ? null
                  : Pill(
                      '${groupDigits(_int(o['sold_qty']))} dona',
                      icon: Icons.shopping_bag,
                      color: p.success,
                    ),
            ),
            const SizedBox(height: AppSpace.md),
          ],
          _Tile(
            label: 'Bugun tayyor bo\'ldi',
            // Faqat oxirgi bo'lim: bosqichlar qo'shilsa bitta mahsulot bir
            // necha marta sanaladi.
            big: !showRevenue,
            value: stages == null
                ? _pending(stagesV)
                : '${groupDigits(_done(stages, Stage.upakovka))} dona',
            onTap: () => context.go(AppSection.production.path),
          ),
          const SizedBox(height: AppSpace.md),
          if (!showRevenue) ...[
            _Tile(
              label: 'Ochiq ishlar',
              value: open?.value == null
                  ? _pending(open)
                  : '${groupDigits(open!.value!)} bichuv',
              onTap: () => context.go(AppSection.production.path),
            ),
            const SizedBox(height: AppSpace.md),
          ],
          _Tile(
            label: 'Ish haqi qoldig\'i',
            value: left == null ? _pending(payroll) : formatSum(left),
            valueColor: (left ?? 0) < 0 ? p.danger : null,
            onTap: () => context.push(AppSection.payroll.path),
            trailing: left == null
                ? null
                : Text(
                    '${percent.round()}% berildi',
                    style: TextStyle(
                      fontSize: AppFont.body,
                      fontWeight: FontWeight.w700,
                      color: p.text,
                    ),
                  ),
            footer: ProgressLine(percent: percent.toDouble()),
          ),
          const SizedBox(height: AppSpace.md),
          _Tile(
            label: 'Omborda tayyor',
            value: stockQty == null
                ? _pending(stockV)
                : '${groupDigits(stockQty)} dona',
            onTap: () => context.push(AppSection.stock.path),
          ),
        ],
      ),
    );
  }
}

/// Son hali yo'q: yuklanmoqda "…", olinmadi "—".
String _pending(AsyncValue<Object?>? v) => (v?.hasError ?? false) ? '—' : '…';

/// Ba'zi sonlar olinmadi: sababi va qayta urinish tugmasi.
class _LoadFailed extends StatelessWidget {
  const _LoadFailed({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Ba\'zi sonlar yuklanmadi',
            style: TextStyle(
              fontSize: AppFont.bodyLarge,
              fontWeight: FontWeight.w700,
              color: p.danger,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          FilledButton.tonal(
            onPressed: onRetry,
            child: const Text('Qayta urinish'),
          ),
        ],
      ),
    );
  }
}

/// Ochiq bichuvlar soni (yengil so'rov: faqat `total` kerak).
final openBatchCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final page = await ref.watch(batchesRepositoryProvider).list({
    'status': 'open',
    'filial_id': ref.watch(selectedFilialProvider),
    'limit': 1,
  });
  return page.total;
});

int _done(List<StageSummary>? list, Stage s) => (list ?? const [])
    .where((e) => e.stage == s)
    .fold(0, (a, e) => a + e.doneToday);

/// "Ishlar" ekranida bo'limlar ostida: har filialda bugun tayyor bo'lgani
/// (Upakovkadan chiqqan dona). Bosilsa shu filial tanlanadi.
class FilialsToday extends ConsumerWidget {
  const FilialsToday({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filials = ref.watch(filialsProvider).value ?? const [];
    if (filials.length < 2) return const SizedBox.shrink();
    final byFilial = ref.watch(_byFilialProvider).value;
    final managers = ref.watch(_managersProvider).value ?? const {};
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.xl),
      child: GroupSection(
        title: 'Filiallar: bugun tayyor',
        children: [
          for (final f in filials)
            GroupRow(
              icon: Icons.store,
              iconColor: AppColors.indigo,
              title: f.name,
              subtitle: managers[f.id],
              value: byFilial == null
                  ? '…'
                  : '${groupDigits(_done(byFilial[f.id], Stage.upakovka))} dona',
              onTap: () =>
                  ref.read(selectedFilialProvider.notifier).select(f.id),
            ),
        ],
      ),
    );
  }
}

/// Bitta ko'rsatkich: yorliq, katta son, ixtiyoriy belgi va chiziq.
class _Tile extends StatelessWidget {
  const _Tile({
    required this.label,
    required this.value,
    this.valueColor,
    this.trailing,
    this.footer,
    this.onTap,
    this.big = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final Widget? trailing;
  final Widget? footer;
  final VoidCallback? onTap;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: AppFont.bodyLarge,
                    fontWeight: FontWeight.w600,
                    color: p.muted,
                  ),
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: AppSpace.sm),
                trailing!,
              ],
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
                fontSize: big ? AppFont.hero : AppFont.headlineLarge,
                fontWeight: FontWeight.w800,
                color: valueColor ?? p.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (footer != null) ...[const SizedBox(height: AppSpace.md), footer!],
        ],
      ),
    );
  }
}
