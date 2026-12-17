import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/auth/role.dart';
import '../../../core/auth/session.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/dash_kit.dart';
import '../../../core/widgets/ios_kit.dart';
import '../../../data/repositories.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart';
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

/// Bir kunlik tushum va sotilgan dona (server hisobi).
typedef DayTotals = ({DateTime day, int revenue, int sold});

/// Oxirgi 7 kun, eskisidan bugungacha. Har kun alohida `/stats/overview`:
/// raqamlar serverda hisoblanadi, ilova qo'shmaydi.
final weekRevenueProvider = FutureProvider.autoDispose<List<DayTotals>>((
  ref,
) async {
  final stats = ref.watch(statsRepositoryProvider);
  final filial = ref.watch(selectedFilialProvider);
  final t = today();
  final days = [for (var i = 6; i >= 0; i--) t.subtract(Duration(days: i))];
  return Future.wait([
    for (final d in days)
      stats
          .get('overview', {
            'filial_id': filial,
            'from': apiDate(d),
            'to': apiDate(d),
          })
          .then((r) {
            final m = r is Map ? r : const {};
            return (
              day: d,
              revenue: _int(m['revenue_uzs']),
              sold: _int(m['sold_qty']),
            );
          }),
  ]);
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

/// Har filialning bugungi tushumi (faqat Boshliq).
final _filialRevenueProvider = FutureProvider.autoDispose<Map<int, int>>((
  ref,
) async {
  final filials = await ref.watch(filialsProvider.future);
  final stats = ref.watch(statsRepositoryProvider);
  final day = apiDate(today());
  final out = <int, int>{};
  await Future.wait([
    for (final f in filials)
      stats
          .get('overview', {'filial_id': f.id, 'from': day, 'to': day})
          .then((r) => out[f.id] = _int(r is Map ? r['revenue_uzs'] : null)),
  ]);
  return out;
});

/// Filial menejerlari ismi (kartochkada ko'rsatish uchun).
final _managersProvider = FutureProvider.autoDispose<Map<int, String>>((
  ref,
) async {
  // Foydalanuvchilar ro'yxatini server faqat Boshliqqa beradi.
  if (ref.watch(currentUserProvider)?.role != Role.boss) return const {};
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

const _shortDays = ['Du', 'Se', 'Ch', 'Pa', 'Ju', 'Sh', 'Ya'];

/// Boshliqning "Asosiy" ekrani — dashboard:
/// 1) bugungi tushum (7 kunlik chiziq bilan), 2) bo'limlar rangli plitkalari,
/// 3) ombor, ochiq bichuvlar, ish haqi qoldig'i, 4) filiallar.
/// Yuklanmagan son "…" bo'lib turadi: 0 bilan adashtirilmasin.
///
/// Managerlarda [showRevenue] `false`: tushum o'rnida bugun tayyor bo'lgani.
class BossDashboard extends ConsumerWidget {
  const BossDashboard({super.key, this.showRevenue = true});

  final bool showRevenue;

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(todayOverviewProvider);
    ref.invalidate(weekRevenueProvider);
    ref.invalidate(_filialRevenueProvider);
    ref.invalidate(openBatchCountProvider);
    ref.invalidate(finishedStockProvider);
    refreshProduction(ref);
    await ref.read(finishedStockProvider.future).then((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.appPalette;
    final weekV = showRevenue ? ref.watch(weekRevenueProvider) : null;
    final open = ref.watch(openBatchCountProvider);
    final stagesV = ref.watch(stageSummariesProvider);
    final stockV = ref.watch(finishedStockProvider);
    final payroll = ref.watch(
      payrollMonthProvider((
        apiMonth(today()),
        ref.watch(selectedFilialProvider),
      )),
    );
    final stages = stagesV.value;
    final stock = stockV.value;
    final rows = payroll.value?.rows;
    // Son kelmadi: internet yoki server xatosi. Cheksiz "…" turmasin.
    final failed = [
      weekV,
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
    final packedToday = stages == null ? null : _done(stages, Stage.upakovka);
    // Bo'limlarda ishdagi dona (Bichuv donada emas, qo'shilmaydi).
    final inWork = stages
        ?.where((s) => s.stage != Stage.bichuv)
        .fold(0, (a, s) => a + s.given + s.inProcess);

    return RefreshIndicator(
      onRefresh: () => _refresh(ref),
      child: LayoutBuilder(
        builder: (context, c) {
          final wide = c.maxWidth >= 700;
          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              if (failed) ...[
                _LoadFailed(onRetry: () => _refresh(ref)),
                const SizedBox(height: AppSpace.md),
              ],
              if (showRevenue)
                _RevenueHero(week: weekV!)
              else
                HeroCard(
                  label: 'Bugun tayyor bo\'ldi',
                  value: packedToday == null
                      ? _pending(stagesV)
                      : groupDigits(packedToday),
                  unit: 'dona',
                  color: AppColors.deepBlue,
                  chips: const [
                    HeroChip('Upakovkadan chiqqani', icon: Icons.inventory_2),
                  ],
                  onTap: () => context.go(AppSection.production.path),
                ),
              DashHeader(
                'Bo\'limlarda jarayonda',
                action: 'Hammasi',
                onAction: () => context.go(AppSection.production.path),
              ),
              _StageGrid(stages: stages, columns: _stageColumns(wide)),
              const DashHeader('Asosiy sonlar'),
              TwoColumns(
                columns: wide ? 3 : 2,
                children: [
                  StatTile(
                    label: 'Omborda',
                    badge: 'hozir',
                    value: stockQty == null
                        ? _pending(stockV)
                        : groupDigits(stockQty),
                    unit: 'dona',
                    note: packedToday == null
                        ? null
                        : '+${groupDigits(packedToday)} bugun',
                    noteColor: p.success,
                    onTap: () => context.push(AppSection.stock.path),
                  ),
                  StatTile(
                    label: 'Ochiq bichuvlar',
                    value: open.value == null
                        ? _pending(open)
                        : groupDigits(open.value!),
                    unit: 'ta',
                    note: inWork == null
                        ? null
                        : 'ishda ${groupDigits(inWork)} dona',
                    onTap: () => context.go(AppSection.production.path),
                  ),
                  if (wide) _payrollTile(context, left, percent, payroll),
                ],
              ),
              if (!wide) ...[
                const SizedBox(height: AppSpace.md),
                _payrollTile(context, left, percent, payroll),
              ],
              _FilialsBlock(showRevenue: showRevenue),
            ],
          );
        },
      ),
    );
  }

  Widget _payrollTile(
    BuildContext context,
    int? left,
    num percent,
    AsyncValue<Object?> payroll,
  ) {
    final p = context.appPalette;
    return StatTile(
      label: 'Ish haqi qoldig\'i · ${monthName(today().month)}',
      value: left == null ? _pending(payroll) : groupDigits(left),
      unit: 'so\'m',
      valueColor: (left ?? 0) > 0 ? p.danger : null,
      note: left == null ? null : '${percent.round()}% berildi',
      footer: ProgressLine(percent: percent.toDouble(), color: p.success),
      onTap: () => context.push(AppSection.payroll.path),
    );
  }
}

/// Bugungi tushum: katta son, sotilgan dona, kechagiga nisbatan foiz va
/// 7 kunlik chiziq.
class _RevenueHero extends StatelessWidget {
  const _RevenueHero({required this.week});

  final AsyncValue<List<DayTotals>> week;

  @override
  Widget build(BuildContext context) {
    final w = week.value;
    final todayV = w?.last;
    final yesterday = w == null || w.length < 2 ? null : w[w.length - 2];
    final delta = todayV == null || yesterday == null
        ? null
        : deltaText(todayV.revenue, yesterday.revenue);
    return HeroCard(
      label: 'Bugungi tushum',
      value: todayV == null ? _pending(week) : groupDigits(todayV.revenue),
      unit: 'so\'m',
      color: AppColors.deepGreen,
      onTap: () => context.go(AppSection.sales.path),
      chips: [
        if (todayV != null)
          HeroChip(
            '${groupDigits(todayV.sold)} dona sotildi',
            icon: Icons.shopping_bag,
          ),
        if (delta != null) HeroChip('$delta kechagiga'),
      ],
      footer: w == null
          ? const SizedBox(height: 70)
          : Sparkline(
              values: [for (final d in w) d.revenue],
              labels: [
                for (var i = 0; i < w.length; i++)
                  i == w.length - 1
                      ? 'Bugun'
                      : _shortDays[w[i].day.weekday - 1],
              ],
              color: Colors.white,
            ),
    );
  }
}

/// Bo'limlar plitkalari: har biri o'z rangida, katta son — bugun tayyor.
class _StageGrid extends StatelessWidget {
  const _StageGrid({required this.stages, required this.columns});

  final List<StageSummary>? stages;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final byStage = {
      for (final s in stages ?? const <StageSummary>[]) s.stage: s,
    };
    final list = Stage.values;
    final rows = <Widget>[];
    for (var i = 0; i < list.length; i += columns) {
      if (rows.isNotEmpty) rows.add(const SizedBox(height: AppSpace.sm));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < columns; j++) ...[
                if (j > 0) const SizedBox(width: AppSpace.sm),
                Expanded(
                  child: i + j < list.length
                      ? _StageTile(
                          stage: list[i + j],
                          summary: byStage[list[i + j]],
                          loaded: stages != null,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return Column(children: rows);
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({
    required this.stage,
    required this.summary,
    required this.loaded,
  });

  final Stage stage;
  final StageSummary? summary;
  final bool loaded;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    // Ishlar ekrani bilan bir xil: jarayonda = berilgan + boshlangan.
    final busy = loaded
        ? groupDigits((s?.given ?? 0) + (s?.inProcess ?? 0))
        : '…';
    final sub = loaded ? 'bajarildi ${groupDigits(s?.doneToday ?? 0)}' : '';
    return Semantics(
      button: true,
      label: '${stage.title}: jarayonda $busy, bugun $sub',
      child: Material(
        color: stage.color,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.push('/batches/stage/${stage.api}'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 6, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Icon(stage.icon, size: 16, color: Colors.white),
                ),
                const SizedBox(height: AppSpace.sm),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    busy,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 26,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpace.xs),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    stage.title,
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (sub.isNotEmpty)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      sub,
                      maxLines: 1,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Filiallar: bugun tayyor dona va (Boshliqda) tushum. Bosilsa shu filial
/// tanlanadi.
class _FilialsBlock extends ConsumerWidget {
  const _FilialsBlock({required this.showRevenue});

  final bool showRevenue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.appPalette;
    // Yordamchi manager faqat o'z filialini ko'radi: boshqalarini server bermaydi.
    final role = ref.watch(currentUserProvider)?.role;
    if (role == null || !canPickFilial(role)) return const SizedBox.shrink();
    final filials = ref.watch(filialsProvider).value ?? const [];
    if (filials.length < 2) return const SizedBox.shrink();
    final byFilial = ref.watch(_byFilialProvider).value;
    final revenue = showRevenue
        ? ref.watch(_filialRevenueProvider).value
        : null;
    final managers = ref.watch(_managersProvider).value ?? const {};
    final selected = ref.watch(selectedFilialProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const DashHeader('Filiallar · bugun'),
        for (final f in filials) ...[
          AppCard(
            selected: selected == f.id,
            onTap: () => ref.read(selectedFilialProvider.notifier).select(f.id),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.indigo,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    CupertinoIcons.building_2_fill,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        f.name,
                        style: TextStyle(
                          fontSize: AppFont.bodyLarge,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                      if (managers[f.id] != null)
                        Text(
                          managers[f.id]!,
                          style: TextStyle(
                            fontSize: AppFont.caption,
                            color: p.muted,
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      byFilial == null
                          ? '…'
                          : '${groupDigits(_done(byFilial[f.id], Stage.upakovka))} dona',
                      style: TextStyle(
                        fontSize: AppFont.bodyLarge,
                        fontWeight: FontWeight.w800,
                        color: p.text,
                      ),
                    ),
                    if (showRevenue)
                      Text(
                        revenue == null ? '…' : formatSum(revenue[f.id] ?? 0),
                        style: TextStyle(
                          fontSize: AppFont.caption,
                          fontWeight: FontWeight.w700,
                          color: p.success,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpace.sm),
        ],
      ],
    );
  }
}

/// Plitkalar ustuni: oxirgi qatorda bitta plitka yolg'iz qolmasin
/// (8 bo'lim → 4 ustun, 9 → 3 ustun).
int _stageColumns(bool wide) {
  final n = Stage.values.length;
  if (wide) return n <= 9 ? n : 8;
  if (n <= 4) return n;
  if (n % 4 == 0) return 4;
  if (n % 3 == 0) return 3;
  return 4;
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
