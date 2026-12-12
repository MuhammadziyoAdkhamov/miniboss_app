import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/branch_repository.dart';
import '../../../core/data/catalog_repository.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/stock_chain.dart';
import '../../ish_yozish/domain/work_models.dart';
import 'money_analytics.dart';
import '../../../core/theme/tokens.dart';

Color _stepColor(ChainStep s) => switch (s) {
  ChainStep.cutting => AppColors.orange,
  ChainStep.averlok => AppColors.slate,
  ChainStep.sewing => AppColors.blue,
  ChainStep.raspa => AppColors.pink,
  ChainStep.cleaning => AppColors.purple,
  ChainStep.ironing => AppColors.teal,
  ChainStep.packaging => AppColors.green,
};

/// Tahlil (pulsiz): zanjir bo'ylab foizlar halqalarda, tanlangan bosqich
/// bo'yicha kunlik ustunlar, eng faol ishchilar va modellar.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  int _days = 7;
  ChainStep? _step;

  /// Tanlangan filial (0 — hammasi). Raqamlar filiallar bo'yicha aralashmasin.
  int _branch = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final entries = ref.watch(allEntriesProvider);
    final allDepts =
        ref.watch(departmentsProvider).value ?? const <Department>[];
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    final auth = ref.watch(authProvider);
    final allBranches =
        auth is AuthLoggedIn &&
        (auth.user.role == Role.bos || auth.user.role == Role.admin);
    final userBranch = auth is AuthLoggedIn ? auth.user.branch : null;
    final branch = allBranches
        ? (branches.any((b) => b.id == _branch) ? _branch : 0)
        : userBranch ?? -1;
    final depts = [
      for (final d in allDepts)
        if (branch == 0 ||
            (branch == -1 ? d.branchId == null : d.branchId == branch))
          d,
    ];
    final catalog = ref.watch(catalogProvider).value;
    final workers = ref.watch(allWorkersProvider).value ?? const <Worker>[];

    final steps = [
      for (final s in ChainStep.values)
        if (depts.any((d) => chainStepOf(d) == s)) s,
    ];
    final sel =
        _step ??
        (steps.contains(ChainStep.sewing)
            ? ChainStep.sewing
            : steps.firstOrNull);
    String stepName(ChainStep s) => context.tr(
      depts.where((d) => chainStepOf(d) == s).firstOrNull?.baseName ?? '',
    );

    return AppShell(
      title: l.analytics,
      activePath: Routes.analytics,
      child: AsyncValueView(
        value: entries,
        onRetry: () => ref.invalidate(allEntriesProvider),
        builder: (all) {
          final stepOf = {for (final d in depts) d.id: chainStepOf(d)};
          // Halqalar: tanlangan filial bo'yicha, boshidan beri har bosqich.
          final stepTotals = <ChainStep, int>{};
          for (final e in collapseSets(all.where((e) => !e.inProgress))) {
            final step = stepOf[e.departmentId];
            if (step == null) continue;
            stepTotals[step] = (stepTotals[step] ?? 0) + e.quantity;
          }
          final today = tashkentToday();
          final from = today.subtract(Duration(days: _days - 1));
          final mine = [
            for (final e in all)
              if (!e.inProgress &&
                  stepOf[e.departmentId] == sel &&
                  !e.date.isBefore(from) &&
                  !e.date.isAfter(today))
                e,
          ];
          final byDay = <DateTime, int>{};
          final byWorker = <int, int>{};
          final byModel = <int, int>{};
          for (final e in collapseSets(mine, byWorker: true)) {
            byWorker[e.workerId] = (byWorker[e.workerId] ?? 0) + e.quantity;
          }
          for (final e in collapseSets(mine)) {
            byDay[e.date] = (byDay[e.date] ?? 0) + e.quantity;
            byModel[e.modelId] = (byModel[e.modelId] ?? 0) + e.quantity;
          }
          final total = byDay.values.fold(0, (a, b) => a + b);
          return PageList(
            spacing: 22,
            onRefresh: () => ref.invalidate(allEntriesProvider),
            children: [
              if (allBranches && branches.length > 1)
                ChoiceGroup<int>(
                  choices: [
                    Choice(0, l.allBranches),
                    for (final b in branches)
                      Choice(b.id, branchName(context, b.id, branches)),
                  ],
                  value: branch,
                  onChanged: (v) => setState(() => _branch = v),
                ),
              // Bos: xomashyo, tayyor mahsulot qiymati, modellar foydasi.
              if (auth is AuthLoggedIn && auth.user.role == Role.bos)
                MoneyAnalytics(branch: branch),
              if (steps.isNotEmpty)
                _Rings(totals: stepTotals, steps: steps, name: stepName),
              if (steps.isNotEmpty)
                ChoiceGroup<ChainStep>(
                  choices: [for (final s in steps) Choice(s, stepName(s))],
                  value: sel,
                  onChanged: (v) => setState(() => _step = v),
                ),
              ChoiceGroup<int>(
                choices: [
                  Choice(7, l.lastDays(7)),
                  Choice(14, l.lastDays(14)),
                  Choice(30, l.lastDays(30)),
                ],
                value: _days,
                onChanged: (v) => setState(() => _days = v),
              ),
              _Summary(
                total: total,
                // O'rtacha — davrdagi barcha kunlarga (ishsiz kunlar ham).
                days: _days,
                color: sel == null ? AppColors.blue : _stepColor(sel),
              ),
              _Bars(
                from: from,
                days: _days,
                byDay: byDay,
                color: sel == null ? AppColors.blue : _stepColor(sel),
              ),
              if (byWorker.isNotEmpty)
                GroupSection(
                  title: l.topWorkers,
                  children: [
                    for (final e in _top(byWorker))
                      GroupRow(
                        title: context.tr(
                          workers
                                  .where((w) => w.id == e.key)
                                  .firstOrNull
                                  ?.fio ??
                              '#${e.key}',
                        ),
                        value: l.pcsShort(e.value),
                      ),
                  ],
                ),
              if (byModel.isNotEmpty && catalog != null)
                GroupSection(
                  title: l.models,
                  children: [
                    for (final e in _top(byModel))
                      GroupRow(
                        title: context.tr(catalog.model(e.key)),
                        value: l.pcsShort(e.value),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  List<MapEntry<int, int>> _top(Map<int, int> m) =>
      (m.entries.toList()..sort((a, b) => b.value.compareTo(a.value)))
          .take(5)
          .toList();
}

/// Zanjir: har bosqich bichuvga nisbatan necha foiz (halqa).
class _Rings extends StatelessWidget {
  const _Rings({required this.totals, required this.steps, required this.name});
  final Map<ChainStep, int> totals;
  final List<ChainStep> steps;
  final String Function(ChainStep) name;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    int totalOf(ChainStep s) => totals[s] ?? 0;
    final base = totalOf(ChainStep.cutting);
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        // Halqalar davr tanlovidan qat'i nazar — boshidan beri jami.
        SizedBox(
          width: double.infinity,
          child: Text(
            l.ringsTitle,
            style: TextStyle(
              fontSize: AppFont.caption,
              color: context.appPalette.muted,
            ),
          ),
        ),
        for (final s in steps)
          SizedBox(
            width: 96,
            child: Column(
              children: [
                ProgressRing(
                  size: 84,
                  stroke: 10,
                  color: _stepColor(s),
                  percent: s == ChainStep.cutting
                      ? 100
                      : (base == 0 ? 0 : totalOf(s) * 100 / base),
                ),
                const SizedBox(height: AppSpace.sm),
                Text(
                  name(s),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: AppFont.caption,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  l.allTimePcs(totalOf(s)),
                  style: TextStyle(
                    fontSize: AppFont.caption,
                    color: context.appPalette.muted,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({
    required this.total,
    required this.days,
    required this.color,
  });
  final int total;
  final int days;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    Widget card(String label, String value) => Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppSpace.lg),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(AppRadius.xl),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(fontSize: AppFont.caption, color: p.muted),
            ),
            const SizedBox(height: AppSpace.xs),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                style: TextStyle(
                  fontSize: AppFont.headlineLarge,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Row(
      children: [
        card(l.pcsTotal, l.pcsShort(total)),
        const SizedBox(width: AppSpace.md),
        card(l.perDayAvg, l.pcsShort(days == 0 ? 0 : (total / days).round())),
      ],
    );
  }
}

/// Kunlik ustunlar: har kun uchun bitta; bugun to'liq rangda, qolganlari
/// biroz och. Bosilsa kun va soni ko'rinadi.
class _Bars extends StatefulWidget {
  const _Bars({
    required this.from,
    required this.days,
    required this.byDay,
    required this.color,
  });
  final DateTime from;
  final int days;
  final Map<DateTime, int> byDay;
  final Color color;

  @override
  State<_Bars> createState() => _BarsState();
}

class _BarsState extends State<_Bars> {
  int? _picked;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
    final days = [
      for (var i = 0; i < widget.days; i++)
        DateTime(widget.from.year, widget.from.month, widget.from.day + i),
    ];
    final max = widget.byDay.values.fold(0, (a, b) => a > b ? a : b);
    final pick = _picked;
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pick == null
                ? l.byDays
                : '${dayHeading(context, days[pick])}: ${l.pcsShort(widget.byDay[days[pick]] ?? 0)}',
            style: const TextStyle(
              fontSize: AppFont.body,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpace.lg),
          SizedBox(
            height: 140,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < days.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => setState(() => _picked = i),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.xxs,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: max == 0
                                  ? 3
                                  : 3 +
                                        110 *
                                            ((widget.byDay[days[i]] ?? 0) /
                                                max),
                              decoration: BoxDecoration(
                                color: i == days.length - 1 || i == pick
                                    ? widget.color
                                    : widget.color.withValues(alpha: 0.45),
                                borderRadius: BorderRadius.circular(
                                  AppRadius.sm,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpace.sm),
                            if (widget.days <= 14)
                              Text(
                                '${days[i].day}',
                                style: TextStyle(
                                  fontSize: AppFont.caption,
                                  color: p.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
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
