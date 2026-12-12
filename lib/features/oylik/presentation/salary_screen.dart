import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/branch_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/excel_button.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../ish_yozish/presentation/model_work_card.dart';
import '../../xodimlar/data/staff_repository.dart';
import '../data/salary_repository.dart';
import '../domain/salary_models.dart';
import '../../../core/theme/tokens.dart';
import 'amount_line.dart';
import 'period_nav.dart';

class SalaryScreen extends ConsumerStatefulWidget {
  const SalaryScreen({super.key});

  @override
  ConsumerState<SalaryScreen> createState() => _SalaryScreenState();
}

class _SalaryScreenState extends ConsumerState<SalaryScreen> {
  int? _periodId;
  bool _closing = false;

  /// Filial filtri: 0 — hamma filial.
  int _branch = 0;

  /// Davrni yopish/qayta ochish: avval tasdiq, xato bo'lsa ko'rsatiladi.
  Future<void> _toggleClosed(SalaryPeriod period) async {
    final l = context.l10n;
    final ok = await confirmDialog(
      context,
      period.closed ? l.reopenPeriodAsk : l.closePeriodAsk,
      confirmLabel: period.closed ? l.reopenPeriod : l.closePeriod,
    );
    if (!ok || !mounted) return;
    // Yopilgandan keyin ham shu davr ko'rinib tursin (birinchi ochiqqa sakramasin).
    setState(() {
      _closing = true;
      _periodId = period.id;
    });
    try {
      await ref
          .read(salaryRepositoryProvider)
          .setClosed(period.id, !period.closed);
    } catch (e) {
      if (mounted) context.toastError(e);
    } finally {
      if (mounted) setState(() => _closing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final periods = ref.watch(periodsProvider);

    return AppShell(
      title: l.salary,
      activePath: Routes.salary,
      child: AsyncValueView(
        value: periods,
        onRetry: () => ref.invalidate(periodsProvider),
        builder: (list) {
          if (list.isEmpty) return const EmptyState();
          final id =
              _periodId ??
              (list.where((p) => !p.closed).firstOrNull ?? list.first).id;
          final period = list.firstWhere(
            (p) => p.id == id,
            orElse: () => list.first,
          );
          // Ro'yxat yangidan eskiga tartiblangan: keyingi indeks — eskiroq.
          final at = list.indexOf(period);
          final report = ref.watch(salaryReportProvider(period.id));
          final branches =
              ref.watch(branchesProvider).value ?? const <Branch>[];
          // Xodim → filial (oylik qatorida filial yo'q, xodimlar ro'yxatidan).
          final staffBranch = {
            for (final m in ref.watch(staffProvider).value ?? const [])
              m.id: m.branch,
          };
          SalaryReport scoped(SalaryReport r) => _branch == 0
              ? r
              : SalaryReport(
                  period: r.period,
                  unpriced: r.unpriced,
                  rows: [
                    for (final row in r.rows)
                      if (staffBranch[row.workerId] == _branch) row,
                  ],
                );
          return PageList(
            onRefresh: () => ref.invalidate(periodsProvider),
            children: [
              PeriodNav(
                label: rangeLabel(context, period.start, period.end),
                onOlder: at < list.length - 1
                    ? () => setState(() => _periodId = list[at + 1].id)
                    : null,
                onNewer: at > 0
                    ? () => setState(() => _periodId = list[at - 1].id)
                    : null,
              ),
              if (branches.length > 1)
                ChoiceGroup<int>(
                  choices: [
                    Choice(0, l.overall),
                    for (final b in branches)
                      Choice(b.id, branchName(context, b.id, branches)),
                  ],
                  value: branches.any((b) => b.id == _branch) ? _branch : 0,
                  onChanged: (v) => setState(() => _branch = v),
                ),
              AsyncValueView(
                value: report.whenData(scoped),
                onRetry: () => ref.invalidate(salaryReportProvider(period.id)),
                builder: (r) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _TotalCard(report: r),
                    const SizedBox(height: AppSpace.xl),
                    if (r.rows.isEmpty)
                      const EmptyState()
                    else
                      GroupSection(
                        children: [
                          for (final row in r.rows)
                            _RowTile(row: row, periodId: period.id),
                        ],
                      ),
                    const SizedBox(height: AppSpace.xl),
                    ExcelButton(
                      path: '/oylik/davrlar/${period.id}/excel',
                      fileName: 'oylik_${period.id}.xlsx',
                    ),
                    const SizedBox(height: AppSpace.md),
                    OutlinedButton.icon(
                      onPressed: _closing ? null : () => _toggleClosed(period),
                      icon: _closing
                          ? const SizedBox.square(
                              dimension: AppIcon.sm,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              period.closed
                                  ? CupertinoIcons.lock_open
                                  : CupertinoIcons.lock,
                            ),
                      label: Text(
                        period.closed ? l.reopenPeriod : l.closePeriod,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.report});
  final SalaryReport report;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Eng muhimi — berilishi kerak bo'lgan qoldiq: pastda, katta.
        SectionCard(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.sm,
          ),
          child: Column(
            children: [
              AmountLine(
                label: l.earned,
                value: somText(context, report.totalPayable),
              ),
              AmountLine(
                label: l.paidLabel,
                value: somText(context, report.totalPaid),
                color: context.appPalette.success,
              ),
              const Divider(),
              AmountLine(
                label: l.balanceLabel,
                value: somText(context, report.totalPayable - report.totalPaid),
                big: true,
              ),
            ],
          ),
        ),
        if (report.period.closed || report.unpriced > 0) ...[
          const SizedBox(height: AppSpace.md),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              if (report.period.closed)
                Pill(
                  l.periodClosed,
                  color: context.appPalette.muted,
                  icon: CupertinoIcons.lock,
                ),
              if (report.unpriced > 0)
                Pill(
                  l.unpricedWarning(report.unpriced),
                  color: context.appPalette.danger,
                  icon: CupertinoIcons.exclamationmark_triangle_fill,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// Daftardagidek: ism — summa; pastida dona va qoldiq (yoki "to'langan").
class _RowTile extends StatelessWidget {
  const _RowTile({required this.row, required this.periodId});
  final SalaryRow row;
  final int periodId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final owed = row.balance > Decimal.zero;
    final p = context.appPalette;
    // Pastki qatordagi holat: qoldiq, narx qo'yilmagan yoki to'langan.
    final Widget status;
    if (owed) {
      status = Text(
        l.balanceAmount(fmtNum(row.balance)),
        maxLines: 1,
        style: TextStyle(
          color: p.muted,
          fontSize: AppFont.label,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      );
    } else if (!row.fixed && row.pieces > 0 && row.total <= Decimal.zero) {
      status = Text(
        l.noRateYet,
        maxLines: 1,
        style: const TextStyle(
          color: AppColors.orange,
          fontSize: AppFont.label,
          fontWeight: FontWeight.w600,
        ),
      );
    } else {
      status = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            CupertinoIcons.checkmark_circle_fill,
            size: AppIcon.sm,
            color: p.success,
          ),
          const SizedBox(width: AppSpace.xs),
          Text(
            l.paidLabel,
            maxLines: 1,
            style: TextStyle(
              color: p.success,
              fontSize: AppFont.label,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }
    return InkWell(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _RowSheet(periodId: periodId, rowId: row.id),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTap),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.lg,
            AppSpace.md,
          ),
          // Summa qator kengligining ko'pi bilan 55% ini oladi: katta son
          // kichrayadi, ism ustuvor qoladi (kichik telefonda ham sig'adi).
          child: LayoutBuilder(
            builder: (context, box) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        context.tr(row.fio),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: AppFont.title,
                          color: p.text,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.md),
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: box.maxWidth * 0.55,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          somText(context, row.total),
                          maxLines: 1,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: p.text,
                            fontSize: AppFont.titleLarge,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpace.xs),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        row.fixed
                            ? l.monthlySalary
                            : l.piecesWorked(row.pieces),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: p.muted,
                          fontSize: AppFont.label,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpace.sm),
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: box.maxWidth * 0.6),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: status,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RowSheet extends ConsumerWidget {
  const _RowSheet({required this.periodId, required this.rowId});
  final int periodId;
  final int rowId;

  /// Amalni bajaradi: muvaffaqiyatda "Saqlandi", xatoda xabar.
  Future<void> _run(BuildContext context, Future<void> Function() f) async {
    final saved = context.l10n.saved;
    try {
      await f();
      if (context.mounted) context.toast(saved);
    } catch (e) {
      if (context.mounted) context.toastError(e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final async = ref.watch(salaryReportProvider(periodId));
    final report = async.value;
    final row = report?.rows.where((r) => r.id == rowId).firstOrNull;
    if (report == null) {
      return async.hasError
          ? ErrorState(
              error: async.error!,
              onRetry: () => ref.invalidate(salaryReportProvider(periodId)),
            )
          : const LoadingState();
    }
    if (row == null) return const EmptyState();
    final repo = ref.read(salaryRepositoryProvider);
    final closed = report.period.closed;

    Widget line(String label, Object value, {Color? color, bool big = false}) =>
        AmountLine(
          label: label,
          value: somText(context, value),
          color: color,
          big: big,
        );

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.xl,
          0,
          AppSpace.xl,
          AppSpace.xl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr(row.fio),
              style: TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w700,
                color: context.appPalette.text,
              ),
            ),
            const SizedBox(height: AppSpace.lg),
            if (row.fixed)
              line(l.monthlySalary, row.earned)
            else ...[
              Text(
                l.workDone,
                style: const TextStyle(
                  fontSize: AppFont.bodyLarge,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpace.md),
              WorkBreakdown(
                workerId: row.workerId,
                from: report.period.start,
                to: report.period.end,
              ),
            ],
            const SizedBox(height: AppSpace.sm),
            line(l.earnedForWork, row.earned),
            line(l.bonus, row.bonus, color: context.appPalette.success),
            line(l.penalty, row.penalty, color: context.appPalette.danger),
            const Divider(),
            line(l.salaryTotal, row.total, big: true),
            line(l.paidLabel, row.paid, color: context.appPalette.success),
            line(l.balanceLabel, row.balance, big: true),
            const SizedBox(height: AppSpace.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: closed
                        ? null
                        : () async {
                            final v = await askNumber(
                              context,
                              title: l.bonus,
                              initial: row.bonus.toBigInt().toInt(),
                            );
                            if (v != null && context.mounted) {
                              await _run(
                                context,
                                () => repo.setBonusPenalty(
                                  periodId,
                                  rowId,
                                  bonus: Decimal.fromInt(v),
                                ),
                              );
                            }
                          },
                    child: Text(l.bonus),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: OutlinedButton(
                    onPressed: closed
                        ? null
                        : () async {
                            final v = await askNumber(
                              context,
                              title: l.penalty,
                              initial: row.penalty.toBigInt().toInt(),
                            );
                            if (v != null && context.mounted) {
                              await _run(
                                context,
                                () => repo.setBonusPenalty(
                                  periodId,
                                  rowId,
                                  penalty: Decimal.fromInt(v),
                                ),
                              );
                            }
                          },
                    child: Text(l.penalty),
                  ),
                ),
              ],
            ),
            if (closed)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.sm),
                child: Text(
                  l.periodClosed,
                  style: TextStyle(color: context.appPalette.muted),
                  textAlign: TextAlign.center,
                ),
              ),
            const SizedBox(height: AppSpace.md),
            AppButton(
              label: l.payNow,
              icon: CupertinoIcons.money_dollar_circle,
              onPressed: row.balance <= Decimal.zero
                  ? null
                  : () async {
                      final initial = row.balance.toString();
                      final raw = await askText(
                        context,
                        title: l.payAmount,
                        initial: initial,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                      );
                      if (raw == null || !context.mounted) return;
                      // O'zgartirilmagan bo'lsa — aniq qoldiq (kasri bilan).
                      final v = raw.trim() == initial
                          ? row.balance
                          : parseMoney(raw);
                      if (v == null || v <= Decimal.zero) {
                        context.toast(l.invalidAmount);
                        return;
                      }
                      // To'lov qaytarilmaydi: summani yana bir bor tasdiqlatamiz.
                      final ok = await confirmDialog(
                        context,
                        l.payConfirmAsk(
                          context.tr(row.fio),
                          somText(context, v),
                        ),
                      );
                      if (!ok || !context.mounted) return;
                      await _run(context, () => repo.pay(periodId, rowId, v));
                    },
            ),
          ],
        ),
      ),
    );
  }
}
