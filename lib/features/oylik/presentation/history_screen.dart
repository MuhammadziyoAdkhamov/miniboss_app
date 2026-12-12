import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/branch_repository.dart';
import '../../../core/data/catalog_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../data/salary_repository.dart';
import '../domain/salary_models.dart';
import '../../../core/theme/tokens.dart';

/// 15 kunlik davr: 1–15 yoki 16–oy oxiri.
typedef HalfMonth = ({DateTime start, DateTime end});

HalfMonth halfMonthOf(DateTime d) => d.day <= 15
    ? (start: DateTime(d.year, d.month), end: DateTime(d.year, d.month, 15))
    : (
        start: DateTime(d.year, d.month, 16),
        end: DateTime(d.year, d.month + 1, 0),
      );

/// Oldingi davr (1–15 → o'tgan oyning 16–oxiri).
HalfMonth previousHalf(HalfMonth h) =>
    halfMonthOf(h.start.subtract(const Duration(days: 1)));

/// Tarix: 15 kunlik oylik — dashboard va ishchilar bo'yicha aniq hisob.
/// Summa = yozilgan dona × shu kungi ishbay narx (server hisoblaydi). Bos
/// hamma filialni ko'radi va to'langanini; boshqaruvchi — o'z filialini.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _Line {
  int pieces = 0;
  Decimal sum = Decimal.zero;
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  late HalfMonth _period = halfMonthOf(tashkentToday());
  int? _branch;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final auth = ref.watch(authProvider);
    final role = auth is AuthLoggedIn ? auth.user.role : Role.tikuvchi;
    final money = role.seesMoney;
    final entries = ref.watch(allEntriesProvider);
    final departments =
        ref.watch(departmentsProvider).value ?? const <Department>[];
    final workers = ref.watch(allWorkersProvider).value ?? const <Worker>[];
    final catalog = ref.watch(catalogProvider).value;
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];

    // Bos: server davri bo'lsa — to'langani shundan.
    Map<int, Decimal> paid = const {};
    if (role == Role.bos) {
      final periods =
          ref.watch(periodsProvider).value ?? const <SalaryPeriod>[];
      final sp = periods
          .where((p) => p.start == _period.start && p.end == _period.end)
          .firstOrNull;
      if (sp != null) {
        final rep = ref.watch(salaryReportProvider(sp.id)).value;
        if (rep != null) {
          paid = {for (final r in rep.rows) r.workerId: r.paid};
        }
      }
    }

    final halves = <HalfMonth>[_current()];
    while (halves.length < 6) {
      halves.add(previousHalf(halves.last));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.history),
        leading: IconButton(
          icon: const Icon(CupertinoIcons.chevron_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: AsyncValueView(
        value: entries,
        onRetry: () => ref.invalidate(allEntriesProvider),
        builder: (list) {
          final deptBranch = {for (final d in departments) d.id: d.branchId};
          final selectedBranch = role == Role.bos || role == Role.admin
              ? _branch
              : auth is AuthLoggedIn
              ? auth.user.branch
              : null;
          final onlyUnassigned =
              role == Role.boshqaruvchi && selectedBranch == null;
          final byWorker = <int, _Line>{};
          final byWorkerItem = <int, Map<(int, int), _Line>>{};
          final counted = <WorkEntry>[];
          for (final e in list) {
            // Jarayondagi ish uchun hali haq hisoblanmaydi.
            if (e.inProgress) continue;
            if (e.date.isBefore(_period.start) || e.date.isAfter(_period.end)) {
              continue;
            }
            if (selectedBranch != null &&
                deptBranch[e.departmentId] != selectedBranch) {
              continue;
            }
            if (onlyUnassigned && deptBranch[e.departmentId] != null) continue;
            final w = byWorker.putIfAbsent(e.workerId, _Line.new);
            final it = byWorkerItem
                .putIfAbsent(e.workerId, () => {})
                .putIfAbsent((e.modelId, e.typeId), _Line.new);
            final amount = e.amount ?? Decimal.zero;
            counted.add(e);
            w.sum += amount;
            it
              ..pieces += e.quantity
              ..sum += amount;
          }
          for (final e in collapseSets(counted, byWorker: true)) {
            byWorker[e.workerId]!.pieces += e.quantity;
          }
          final names = {for (final w in workers) w.id: w.fio};
          final rows = byWorker.entries.toList()
            ..sort((a, b) => b.value.sum.compareTo(a.value.sum));
          final total = rows.fold(Decimal.zero, (a, r) => a + r.value.sum);
          final pieces = rows.fold(0, (a, r) => a + r.value.pieces);
          final paidTotal = rows.fold(
            Decimal.zero,
            (a, r) => a + (paid[r.key] ?? Decimal.zero),
          );

          Widget card(String title, String value, Color color) => Container(
            width: 160,
            padding: const EdgeInsets.all(AppSpace.lg),
            decoration: BoxDecoration(
              color: context.appPalette.surface,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: color.withValues(alpha: 0.4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: AppFont.caption,
                    color: context.appPalette.muted,
                  ),
                ),
                const SizedBox(height: AppSpace.sm),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: AppFont.headline,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          );

          return ListView(
            padding: const EdgeInsets.all(AppSpace.lg),
            children: [
              // Davr tanlovi: joriy va oldingi 15 kunliklar.
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final h in halves)
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpace.sm),
                        child: ChoiceChip(
                          label: Text(
                            '${shortDate(h.start)} – ${shortDate(h.end)}',
                            style: const TextStyle(fontSize: AppFont.label),
                          ),
                          selected: h.start == _period.start,
                          onSelected: (_) => setState(() => _period = h),
                        ),
                      ),
                  ],
                ),
              ),
              if ((role == Role.bos || role == Role.admin) &&
                  branches.length > 1) ...[
                const SizedBox(height: AppSpace.sm),
                Wrap(
                  spacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(l.allBranches),
                      selected: _branch == null,
                      onSelected: (_) => setState(() => _branch = null),
                    ),
                    for (final b in branches)
                      ChoiceChip(
                        label: Text(context.tr(b.name)),
                        selected: _branch == b.id,
                        onSelected: (_) => setState(() => _branch = b.id),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: AppSpace.lg),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  if (money)
                    card(l.salaryEarned, somText(context, total), Colors.green),
                  if (role == Role.bos) ...[
                    card(
                      l.salaryPaid,
                      somText(context, paidTotal),
                      Colors.blue,
                    ),
                    card(
                      l.salaryLeft,
                      somText(context, total - paidTotal),
                      Colors.orange,
                    ),
                  ],
                  card(l.workersLabel, '${rows.length}', Colors.purple),
                  card(l.piecesLabel, l.pcsShort(pieces), Colors.teal),
                ],
              ),
              if (!money)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.md),
                  child: Text(
                    l.salaryNeedsServer,
                    style: TextStyle(
                      fontSize: AppFont.caption,
                      color: context.appPalette.muted,
                    ),
                  ),
                ),
              const SizedBox(height: AppSpace.lg),
              if (rows.isEmpty)
                Text(
                  l.noEntriesPeriod,
                  style: const TextStyle(fontSize: AppFont.body),
                )
              else
                GroupSection(
                  title: l.byWorkers,
                  children: [
                    for (final r in rows)
                      GroupRow(
                        title: context.tr(names[r.key] ?? '#${r.key}'),
                        subtitle: l.pcsShort(r.value.pieces),
                        value: money
                            ? somText(context, r.value.sum)
                            : l.pcsShort(r.value.pieces),
                        onTap: () => showModalBottomSheet<void>(
                          context: context,
                          showDragHandle: true,
                          isScrollControlled: true,
                          builder: (_) => SafeArea(
                            child: ListView(
                              shrinkWrap: true,
                              padding: const EdgeInsets.fromLTRB(
                                AppSpace.lg,
                                0,
                                AppSpace.lg,
                                AppSpace.lg,
                              ),
                              children: [
                                Text(
                                  context.tr(names[r.key] ?? '#${r.key}'),
                                  style: const TextStyle(
                                    fontSize: AppFont.titleLarge,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: AppSpace.md),
                                for (final MapEntry(key: (m, t), value: v)
                                    in byWorkerItem[r.key]!.entries)
                                  GroupRow(
                                    title: catalog == null
                                        ? '#$m'
                                        : '${context.tr(catalog.model(m))} · ${context.tr(catalog.type(t))}',
                                    subtitle: money && v.pieces > 0
                                        ? '${l.pcsShort(v.pieces)} × ${fmtNum((v.sum / Decimal.fromInt(v.pieces)).toDecimal(scaleOnInfinitePrecision: 0))}'
                                        : null,
                                    value: money
                                        ? somText(context, v.sum)
                                        : l.pcsShort(v.pieces),
                                  ),
                                if (role == Role.bos && paid[r.key] != null)
                                  GroupRow(
                                    title: l.salaryPaid,
                                    value: somText(context, paid[r.key]!),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }

  HalfMonth _current() => halfMonthOf(tashkentToday());
}
