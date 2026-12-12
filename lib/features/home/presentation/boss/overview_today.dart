part of '../boss_overview.dart';

/// Hozirgi oylik davri (15 kunlik): faqat bugun ichida bo'lgani. Bunday
/// davr bo'lmasa — null (eski yoki kelgusi davr ko'rsatilmaydi).
SalaryPeriod? _currentPeriod(List<SalaryPeriod> periods) {
  final today = tashkentToday();
  return periods
      .where((p) => !today.isBefore(p.start) && !today.isAfter(p.end))
      .firstOrNull;
}

/// Matn: yuklanayotgan bo'lsa "…", xato bo'lsa "—", bo'lmasa qiymat.
/// Qiymat null bo'lishi mumkin (masalan, demo'da foyda hisobi yo'q).
String _asyncText<T>(AsyncValue<T> v, String Function(T data) text) =>
    v.hasValue
    ? text(v.requireValue)
    : v.hasError
    ? '—'
    : '…';

/// Mato omboridagi kg (va metr) — [branch] berilsa, faqat shu filial matosi.
({Decimal kg, Decimal meter}) _fabricTotals(List<Fabric> list, int? branch) {
  var kg = Decimal.zero;
  var meter = Decimal.zero;
  for (final f in list) {
    if (branch != null && f.branchId != branch) continue;
    if (f.unit == 'kg') {
      kg += f.stock;
    } else {
      meter += f.stock;
    }
  }
  return (kg: kg, meter: meter);
}

/// Mato ombori qatori: kg katta, metr bo'lsa — izohda.
_StatRow _fabricRow(
  BuildContext context,
  AsyncValue<List<Fabric>> fabrics,
  int? branch,
) {
  final l = context.l10n;
  final t = fabrics.value == null
      ? null
      : _fabricTotals(fabrics.value!, branch);
  return _StatRow(
    icon: CupertinoIcons.cube_box_fill,
    color: AppColors.orange,
    label: l.fabricWarehouse,
    value: _asyncText(
      fabrics,
      (_) => '${fmtNum(t!.kg.round(scale: 1))} ${l.kg}',
    ),
    subtitle: t != null && t.meter > Decimal.zero
        ? '${fmtNum(t.meter.round(scale: 1))} ${l.meter}'
        : null,
    onTap: () => context.go(Routes.fabric),
  );
}

/// Ishlab chiqarish: Bichildi / Tikildi / Qadoqlandi — har bosqich alohida
/// katakda (bosqichlar hech qachon qo'shilmaydi). Son — tanlangan davrda
/// shu bosqichning asosiy bo'limida qabul qilingan komplekt ("Jarayonda"
/// ish sanalmaydi). Bir xil bosqich filiallar bo'yicha qo'shiladi.
/// [departments] — ostida bo'limlar ro'yxati (filial sahifasida).
class _ProductionStages extends ConsumerWidget {
  const _ProductionStages({required this.branch, this.departments = false});
  final int? branch;
  final bool departments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final range = _range(ref);
    final depts = ref.watch(departmentsProvider).value ?? const <Department>[];
    final q = (branch: branch, from: range.from, to: range.to);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(
          l.production,
          // Umumiy ko'rinishdan — filiallar kesimiga.
          onTap: branch == null ? () => context.push(Routes.branches) : null,
        ),
        AsyncValueView(
          value: ref.watch(processProvider(q)),
          onRetry: () => ref.invalidate(processProvider(q)),
          builder: (all) {
            final done = <int, int>{};
            for (final e in all) {
              done[e.departmentId] = (done[e.departmentId] ?? 0) + e.done;
            }
            // Bo'limlarda filial bo'lmasa (demo) — hammasi shu filialniki:
            // sonlar baribir serverda filial bo'yicha ajratilgan.
            final split = depts.any((d) => d.branchId != null);
            final scoped = [
              for (final d in depts)
                if (branch == null || !split || d.branchId == branch) d,
            ];
            // Har filialning o'z asosiy bo'limlari (demo'da filial yo'q —
            // bitta guruh).
            final groups = <int?, List<Department>>{};
            for (final d in scoped) {
              groups.putIfAbsent(d.branchId, () => []).add(d);
            }
            final totals = <StageKind, int>{};
            for (final g in groups.values) {
              mainStages(g).forEach(
                (k, d) => totals[k] = (totals[k] ?? 0) + (done[d.id] ?? 0),
              );
            }
            String title(StageKind k) => switch (k) {
              StageKind.cutting => l.stageCutDone,
              StageKind.sewing => l.stageSewnDone,
              StageKind.packaging => l.stagePackedDone,
            };
            final rows = [
              for (final d in scoped)
                if (done[d.id] case final n? when n > 0) (d, n),
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _StageCells(
                  cells: [
                    for (final k in StageKind.values)
                      (
                        title(k),
                        switch (totals[k]) {
                          final n? => fmtNum(n),
                          null => '—',
                        },
                      ),
                  ],
                ),
                if (departments && rows.isNotEmpty) ...[
                  const SizedBox(height: AppSpace.md),
                  GroupSection(
                    title: l.homeDepartments,
                    children: [
                      for (final (d, n) in rows)
                        GroupRow(
                          title: context.tr(d.baseName),
                          value: l.pcsShort(n),
                          onTap: () => context.push(Routes.stage(d.id)),
                        ),
                    ],
                  ),
                ],
                _Footnote(l.productionStagesHint),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Oq karta ichida uch katak: bosqich nomi va katta son.
class _StageCells extends StatelessWidget {
  const _StageCells({required this.cells});

  /// (bosqich nomi, son).
  final List<(String, String)> cells;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Container(
      padding: const EdgeInsets.all(AppSpace.md),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, (label, value)) in cells.indexed) ...[
              if (i > 0) const SizedBox(width: AppSpace.sm),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.xs,
                    vertical: AppSpace.md,
                  ),
                  decoration: BoxDecoration(
                    color: p.fill,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Nom kesilmasin: faqat juda katta shriftda biroz
                      // kichrayadi (odatda — to'liq o'lchamda).
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: AppFont.label,
                            fontWeight: FontWeight.w600,
                            color: p.muted,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppSpace.xs),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          value,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: AppFont.headlineLarge,
                            fontWeight: FontWeight.w800,
                            color: p.text,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Sotuv va ombor: davrda sotilgan (dona + summa), tayyor mahsulot (dona),
/// mato ombori (kg).
class _SalesStock extends ConsumerWidget {
  const _SalesStock();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final fin = ref.watch(financeProvider);
    final s = fin.value;
    final stock = ref.watch(stockProvider);
    final prev = ref.watch(previousSalesProvider).value;
    final pieces = s?.salesPiecesOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(l.salesAndStock),
        _StatGroup(
          children: [
            _StatRow(
              icon: CupertinoIcons.bag_fill,
              color: AppColors.pink,
              label: l.kpiSold,
              value: _asyncText(
                fin,
                (s) => switch (s.salesPiecesOrNull) {
                  final n? => l.pcsShort(n),
                  null => '—',
                },
              ),
              subtitle: switch (s?.incomeOrNull) {
                final v? => somText(context, v.round()),
                null => null,
              },
              note: prev == null || pieces == null
                  ? null
                  : percentChange(pieces, prev.pieces),
              onTap: () => context.go(Routes.sales),
            ),
            _StatRow(
              icon: CupertinoIcons.cube_box_fill,
              color: AppColors.indigo,
              label: l.readyStock,
              value: _asyncText(stock, (v) => l.pcsShort(stockSetCount(v))),
              onTap: () => context.go(Routes.sales),
            ),
            _fabricRow(context, ref.watch(fabricsProvider), null),
          ],
        ),
        if (s != null && s.lacks(FinancePart.sales))
          _MissingLine(
            parts: const {FinancePart.sales},
            onRetry: () => ref.invalidate(financeProvider),
          ),
      ],
    );
  }
}

/// Oylik, qarz, zakazlar: hozirgi davrda berilishi kerak oylik, mijozlar
/// qarzi va kechikkan zakazlar soni. Har biri o'z sahifasiga olib boradi.
class _Dues extends ConsumerWidget {
  const _Dues();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final today = tashkentToday();
    final fin = ref.watch(financeProvider);
    final s = fin.value;
    final periods = ref.watch(periodsProvider);
    final current = _currentPeriod(periods.value ?? const []);
    final report = current == null
        ? null
        : ref.watch(salaryReportProvider(current.id));
    final orders = ref.watch(ordersProvider);
    final overdue = orders.value
        ?.where(
          (o) =>
              (o.status == OrderStatus.yangi ||
                  o.status == OrderStatus.jarayonda) &&
              o.isOverdue(today),
        )
        .length;
    final debt = s?.debtOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionTitle(l.duesTitle),
        _StatGroup(
          children: [
            _StatRow(
              icon: CupertinoIcons.creditcard_fill,
              color: AppColors.green,
              label: l.salaryDue,
              stacked: true,
              subtitle: current == null
                  ? null
                  : rangeLabel(context, current.start, current.end),
              value: switch (report) {
                final r? => _asyncText(
                  r,
                  (v) =>
                      somText(context, (v.totalPayable - v.totalPaid).round()),
                ),
                // Davr yo'q (yoki davrlar kelmadi).
                null => _asyncText(periods, (_) => '—'),
              },
              onTap: () => context.go(Routes.salary),
            ),
            _StatRow(
              icon: CupertinoIcons.person_crop_circle_badge_exclam,
              color: AppColors.red,
              label: l.customerDebts,
              stacked: true,
              value: _asyncText(
                fin,
                (_) => debt == null ? '—' : somText(context, debt.round()),
              ),
              valueColor: debt != null && debt > Decimal.zero ? p.danger : null,
              onTap: () => context.go(Routes.sales),
            ),
            _StatRow(
              icon: CupertinoIcons.clock_fill,
              color: AppColors.orange,
              label: l.overdueOrdersLabel,
              value: _asyncText(orders, (_) => fmtNum(overdue ?? 0)),
              valueColor: (overdue ?? 0) > 0 ? p.danger : null,
              onTap: () => context.go(Routes.orders),
            ),
          ],
        ),
        if (s != null && s.lacks(FinancePart.debts))
          _MissingLine(
            parts: const {FinancePart.debts},
            onRetry: () => ref.invalidate(financeProvider),
          ),
      ],
    );
  }
}
