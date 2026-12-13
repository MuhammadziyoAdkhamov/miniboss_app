import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/branch_repository.dart';
import '../../../core/data/catalog_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../data/salary_repository.dart';
import '../domain/salary_models.dart';
import '../../../core/theme/tokens.dart';
import 'period_nav.dart';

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
    // halves yangidan eskiga: keyingi indeks — eskiroq davr.
    final at = halves.indexWhere((h) => h.start == _period.start);

    return AppShell(
      title: l.history,
      activePath: Routes.history,
      child: AsyncValueView(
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
          final paidTotal = rows.fold(
            Decimal.zero,
            (a, r) => a + (paid[r.key] ?? Decimal.zero),
          );

          // Qisqa hisob: o'ngda katta son (raqamlar ustma-ust tekis).
          final summary = GroupSection(
            children: [
              if (money)
                GroupRow(title: l.salaryEarned, value: somText(context, total)),
              if (role == Role.bos) ...[
                GroupRow(
                  title: l.salaryPaid,
                  value: somText(context, paidTotal),
                  valueColor: context.appPalette.success,
                ),
                GroupRow(
                  title: l.salaryLeft,
                  value: somText(context, total - paidTotal),
                  valueColor: AppColors.orange,
                ),
              ],
              // Umumiy "jami dona" yo'q: turli bosqichlar qo'shilmaydi
              // (bitta mahsulot har bosqichdan o'tadi). Har ishchining o'z
              // soni pastdagi ro'yxatda.
              GroupRow(title: l.workersLabel, value: '${rows.length}'),
            ],
          );

          void openWorker(int id) => showModalBottomSheet<void>(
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
                    context.tr(names[id] ?? '#$id'),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFont.titleLarge,
                      fontWeight: FontWeight.w700,
                      color: context.appPalette.text,
                    ),
                  ),
                  const SizedBox(height: AppSpace.lg),
                  GroupSection(
                    children: [
                      for (final MapEntry(key: (m, t), value: v)
                          in byWorkerItem[id]!.entries)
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
                    ],
                  ),
                  if (role == Role.bos && paid[id] != null) ...[
                    const SizedBox(height: AppSpace.lg),
                    GroupSection(
                      children: [
                        GroupRow(
                          title: l.salaryPaid,
                          value: somText(context, paid[id]!),
                          valueColor: context.appPalette.success,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );

          return PageList(
            spacing: AppSpace.lg,
            onRefresh: () => ref.invalidate(allEntriesProvider),
            children: [
              // Davr tanlovi: joriy va oldingi 15 kunliklar (‹ ›).
              PeriodNav(
                label: rangeLabel(context, _period.start, _period.end),
                onOlder: at >= 0 && at < halves.length - 1
                    ? () => setState(() => _period = halves[at + 1])
                    : null,
                // Tanlangan davr ro'yxatdan chiqib qolgan bo'lsa (sahifa uzoq
                // ochiq turgan) — "keyingi" joriy davrga qaytaradi.
                onNewer: at > 0
                    ? () => setState(() => _period = halves[at - 1])
                    : at < 0
                    ? () => setState(() => _period = halves.first)
                    : null,
              ),
              if ((role == Role.bos || role == Role.admin) &&
                  branches.length > 1)
                ChoiceGroup<int>(
                  choices: [
                    Choice(0, l.allBranches),
                    for (final b in branches)
                      Choice(b.id, branchName(context, b.id, branches)),
                  ],
                  value: _branch ?? 0,
                  onChanged: (v) => setState(() => _branch = v == 0 ? null : v),
                ),
              summary,
              if (!money)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                  child: Text(
                    l.salaryNeedsServer,
                    style: TextStyle(
                      fontSize: AppFont.label,
                      color: context.appPalette.muted,
                    ),
                  ),
                ),
              if (rows.isEmpty)
                EmptyState(message: l.noEntriesPeriod)
              else
                GroupSection(
                  title: l.byWorkers,
                  children: [
                    for (final r in rows)
                      GroupRow(
                        title: context.tr(names[r.key] ?? '#${r.key}'),
                        // Pul ko'rinmasa dona o'ngda — pastda takrorlanmaydi.
                        subtitle: money ? l.pcsShort(r.value.pieces) : null,
                        value: money
                            ? somText(context, r.value.sum)
                            : l.pcsShort(r.value.pieces),
                        onTap: () => openWorker(r.key),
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
