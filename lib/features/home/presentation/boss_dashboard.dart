import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/auth/role.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../data/repositories.dart';
import '../../../theme/stage_style.dart';
import '../../payroll/data/payroll_providers.dart';
import '../../production/data/production_repository.dart';
import '../../production/domain/production.dart';
import '../../sales/sales_providers.dart';

int _int(Object? v) =>
    v is num ? v.round() : (num.tryParse('${v ?? ''}') ?? 0).round();

/// Bugungi umumiy ko'rsatkichlar (`/stats/overview`, bugun).
final _todayOverviewProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) async {
    final day = apiDate(today());
    final r = await ref.watch(statsRepositoryProvider).get('overview', {
      'filial_id': ref.watch(selectedFilialProvider),
      'from': day,
      'to': day,
    });
    return r is Map<String, dynamic> ? r : const {};
  },
);

/// Har filial bo'yicha bo'limlar xulosasi (bugun).
final _byFilialProvider =
    FutureProvider.autoDispose<Map<int, List<StageSummary>>>((ref) async {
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

/// Boshliqning "Asosiy" ekrani: bugungi tushum, bo'limlar, filiallar, oylik.
class BossDashboard extends ConsumerWidget {
  const BossDashboard({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(_todayOverviewProvider);
    ref.invalidate(_byFilialProvider);
    ref.invalidate(finishedStockProvider);
    refreshProduction(ref);
    await ref
        .read(_todayOverviewProvider.future)
        .catchError((_) => const <String, dynamic>{});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overview = ref.watch(_todayOverviewProvider);
    final stages = ref.watch(stageSummariesProvider).value ?? const [];
    final byFilial = ref.watch(_byFilialProvider).value ?? const {};
    final filials = ref.watch(filialsProvider).value ?? const [];
    final managers = ref.watch(_managersProvider).value ?? const {};
    final stock = ref.watch(finishedStockProvider).value ?? const [];
    final month = apiMonth(today());
    final payroll = ref
        .watch(payrollMonthProvider((month, ref.watch(selectedFilialProvider))))
        .value;

    int done(Stage s) =>
        stages.where((e) => e.stage == s).fold(0, (a, e) => a + e.doneToday);
    final others = stages
        .where(
          (e) => !{Stage.bichuv, Stage.tikuv, Stage.upakovka}.contains(e.stage),
        )
        .fold(0, (a, e) => a + e.doneToday);
    final o = overview.value ?? const {};
    final revenue = _int(o['revenue_uzs']);
    final sold = _int(o['sold_qty']);
    final rows = payroll?.rows ?? const [];
    final earned = rows.fold(0, (a, r) => a + r.earnedUzs);
    final paid = rows.fold(0, (a, r) => a + r.paidUzs + r.advancesUzs);
    final left = rows.fold(0, (a, r) => a + r.closingUzs);
    final stockQty = stock.fold(0, (a, r) => a + r.qty);

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _Glass(
            onTap: () => context.go(AppSection.sales.path),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Muted('Bugungi tushum'),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    overview.isLoading && !overview.hasValue
                        ? '…'
                        : formatSum(revenue),
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _Pill(
                  '${groupDigits(sold)} ta sotilgan',
                  const Color(0xFF34C759),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _Title('Bugun'),
          LayoutBuilder(
            builder: (context, c) {
              final w = (c.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final (label, value, color, icon, stage) in [
                    (
                      'Bichuv',
                      done(Stage.bichuv),
                      Stage.bichuv.color,
                      Stage.bichuv.icon,
                      Stage.bichuv,
                    ),
                    (
                      'Tikuv',
                      done(Stage.tikuv),
                      Stage.tikuv.color,
                      Stage.tikuv.icon,
                      Stage.tikuv,
                    ),
                    (
                      'Upakovka',
                      done(Stage.upakovka),
                      Stage.upakovka.color,
                      Stage.upakovka.icon,
                      Stage.upakovka,
                    ),
                    (
                      "Boshqa bo'limlar",
                      others,
                      const Color(0xFFAF52DE),
                      CupertinoIcons.square_grid_2x2_fill,
                      null,
                    ),
                  ])
                    SizedBox(
                      width: w,
                      child: _StageCard(
                        label: label,
                        value: value,
                        color: color,
                        icon: icon,
                        onTap: () => context.push(
                          stage == null
                              ? AppSection.production.path
                              : '/batches/stage/${stage.api}',
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          if (filials.length > 1) ...[
            const SizedBox(height: 22),
            const _Title("Filiallar bo'yicha"),
            SizedBox(
              height: 118,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filials.length,
                separatorBuilder: (_, _) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final f = filials[i];
                  final qty = (byFilial[f.id] ?? const <StageSummary>[]).fold(
                    0,
                    (a, e) => a + e.doneToday,
                  );
                  return SizedBox(
                    width: 200,
                    child: _Glass(
                      onTap: () => ref
                          .read(selectedFilialProvider.notifier)
                          .select(f.id),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          _Muted(managers[f.id] ?? '—'),
                          const Spacer(),
                          Text(
                            '${groupDigits(qty)} ta',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 22),
          _Glass(
            onTap: () => context.push(AppSection.payroll.path),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _Muted('Oylik · ${monthName(today().month)}'),
                    ),
                    _Pill(
                      'Omborda: ${groupDigits(stockQty)} ta',
                      const Color(0xFF34C759),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Qoldiq: ${formatSum(left)}',
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                _KV('Hisoblandi', formatSum(earned)),
                _KV("To'langan", formatSum(paid)),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    minHeight: 8,
                    value: earned <= 0
                        ? 0
                        : (paid / earned).clamp(0, 1).toDouble(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Glass extends StatelessWidget {
  const _Glass({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.4)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: const EdgeInsets.all(18), child: child),
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    this.onTap,
  });

  final String label;
  final int value;
  final Color color;
  final IconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color.withValues(alpha: 0.16),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: BorderSide(color: color.withValues(alpha: 0.45)),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${groupDigits(value)} ta',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: color.withValues(alpha: 0.4)),
    ),
    child: Text(
      text,
      style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.w600),
    ),
  );
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10, left: 2),
    child: Text(
      text,
      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
    ),
  );
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontSize: 17,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );
}

class _KV extends StatelessWidget {
  const _KV(this.k, this.v);

  final String k;
  final String v;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 2),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$k: ',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          TextSpan(
            text: v,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
      style: const TextStyle(fontSize: 17),
    ),
  );
}
