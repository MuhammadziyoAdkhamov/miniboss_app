part of '../boss_overview.dart';

/// Hozirgi jarayon: har model bo'yicha har bosqichda "ishda" (Jarayonda,
/// sanasidan qat'i nazar) va tanlangan davrda "tayyor" (qabul qilingan).
/// Bichuvda "Bichilyapti". Real vaqtda yangilanadi.
class _Process extends ConsumerWidget {
  const _Process({required this.branch});
  final int? branch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final range = _range(ref);
    final depts = ref.watch(departmentsProvider).value ?? const <Department>[];
    final catalog = ref.watch(catalogProvider).value;
    final q = (branch: branch, from: range.from, to: range.to);
    return AsyncValueView(
      value: ref.watch(processProvider(q)),
      onRetry: () => ref.invalidate(processProvider(q)),
      builder: (all) {
        // Bo'limlarda filial bo'lmasa (demo) — hammasi shu filialniki:
        // sonlar baribir serverda filial bo'yicha ajratilgan.
        final split = depts.any((d) => d.branchId != null);
        final byId = {
          for (final d in depts)
            if (branch == null || !split || d.branchId == branch) d.id: d,
        };
        int order(Department d) => chainStepOf(d)?.index ?? 99;
        // model → bosqich nomi → (ishda, tayyor, tartib). Server komplekt
        // hisobida beradi; filiallardagi bir xil bosqich qo'shiladi.
        final rows = <int, Map<String, (int, int, int)>>{};
        for (final e in all) {
          final d = byId[e.departmentId];
          if (d == null) continue;
          final m = rows.putIfAbsent(e.modelId, () => {});
          final prev = m[d.baseName] ?? (0, 0, order(d));
          m[d.baseName] = (prev.$1 + e.busy, prev.$2 + e.done, prev.$3);
        }
        final models = rows.keys.toList()
          ..sort(
            (a, b) => (catalog?.model(a) ?? '$a').compareTo(
              catalog?.model(b) ?? '$b',
            ),
          );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionTitle(l.processTitle),
            if (models.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                child: Text(
                  l.processEmpty,
                  style: TextStyle(fontSize: AppFont.body, color: p.muted),
                ),
              )
            else
              for (final (i, m) in models.indexed) ...[
                if (i > 0) const SizedBox(height: AppSpace.sm),
                _ProcessCard(
                  title: catalog?.model(m) ?? '$m',
                  stages: rows[m]!.entries.toList()
                    ..sort((a, b) => a.value.$3.compareTo(b.value.$3)),
                ),
              ],
          ],
        );
      },
    );
  }
}

class _ProcessCard extends StatelessWidget {
  const _ProcessCard({required this.title, required this.stages});
  final String title;
  final List<MapEntry<String, (int, int, int)>> stages;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = context.appPalette;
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
            title,
            style: TextStyle(
              fontSize: AppFont.title,
              fontWeight: FontWeight.w800,
              color: p.text,
            ),
          ),
          const SizedBox(height: AppSpace.sm),
          Wrap(
            spacing: AppSpace.sm,
            runSpacing: AppSpace.sm,
            children: [
              for (final MapEntry(key: name, value: (busy, done, order))
                  in stages)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.md,
                    vertical: AppSpace.sm,
                  ),
                  decoration: BoxDecoration(
                    color: p.fill,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: '${context.tr(name)}  ',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        if (busy > 0)
                          TextSpan(
                            text: order == ChainStep.cutting.index
                                ? '${l.cuttingNow} $busy'
                                : l.processInWork(busy),
                            style: const TextStyle(color: AppColors.orange),
                          ),
                        if (busy > 0 && done > 0) const TextSpan(text: ' · '),
                        if (done > 0)
                          TextSpan(
                            text: l.processDone(done),
                            style: TextStyle(color: p.success),
                          ),
                      ],
                    ),
                    style: TextStyle(fontSize: AppFont.label, color: p.text),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Filiallar bo'yicha ish ("Filiallar" sahifasi): har filial — bitta karta,
/// ichida Bichuv, Tikuv, Upakovka (asosiy bo'limlar) — har biri alohida
/// katakda. Bosqichlar yig'indisi (umumiy dona) ko'rsatilmaydi. Tarkib
/// (kostyum+kofta) bitta sanaladi, "Jarayonda" ish sanalmaydi. Karta
/// bosilsa — filial sahifasi (to'liq tahlil).
class _BranchTable extends ConsumerWidget {
  const _BranchTable();

  static const _kinds = [
    StageKind.cutting,
    StageKind.sewing,
    StageKind.packaging,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final range = _range(ref);
    final branches = ref.watch(branchesProvider).value ?? const <Branch>[];
    final depts = ref.watch(departmentsProvider).value ?? const <Department>[];
    final q = (branch: null, from: range.from, to: range.to);
    return AsyncValueView(
      value: ref.watch(processProvider(q)),
      onRetry: () => ref.invalidate(processProvider(q)),
      builder: (all) {
        // Demo'da bo'limda filial yo'q — bitta qator.
        final split = depts.any((d) => d.branchId != null);
        final rows = <(String, int?, List<Department>)>[
          if (split)
            for (final b in branches)
              (
                branchName(context, b.id, branches),
                b.id,
                [
                  for (final d in depts)
                    if (d.branchId == b.id) d,
                ],
              )
          else
            (
              branches.isEmpty
                  ? l.homeDepartments
                  : branchName(context, branches.first.id, branches),
              null,
              depts,
            ),
        ];
        int count(Department d) => all
            .where((e) => e.departmentId == d.id)
            .fold(0, (a, e) => a + e.done);
        String title(StageKind k) => switch (k) {
          StageKind.cutting => l.stageBichuv,
          StageKind.sewing => l.stageTikuv,
          StageKind.packaging => l.stageUpakovka,
        };
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SectionTitle(l.productionByBranch),
            for (final (i, (name, id, list)) in rows.indexed) ...[
              if (i > 0) const SizedBox(height: AppSpace.sm),
              _BranchCard(
                name: name,
                cells: [
                  for (final k in _kinds)
                    (
                      title(k),
                      switch (mainStages(list)[k]) {
                        final d? => fmtNum(count(d)),
                        null => '—',
                      },
                    ),
                ],
                // Filial sahifasi: pul, ishlab chiqarish, jarayon, xodimlar.
                // Demo'da bo'limlar filialga bo'linmagan — birinchi filial.
                onTap: switch (id ?? branches.firstOrNull?.id) {
                  final b? => () => context.push(Routes.branch(b)),
                  null => null,
                },
              ),
            ],
            _Footnote(l.branchTableHint),
          ],
        );
      },
    );
  }
}

/// Bitta filial kartasi: nom va › tepada, pastda bosqichlar kataklari.
class _BranchCard extends StatelessWidget {
  const _BranchCard({
    required this.name,
    required this.cells,
    required this.onTap,
  });
  final String name;

  /// (bosqich nomi, son).
  final List<(String, String)> cells;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpace.xs,
                  0,
                  0,
                  AppSpace.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFont.title,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                    ),
                    Icon(
                      CupertinoIcons.chevron_forward,
                      size: AppIcon.sm,
                      color: p.chevron,
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  for (final (i, (label, value)) in cells.indexed) ...[
                    if (i > 0) const SizedBox(width: AppSpace.sm),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpace.xs,
                          vertical: AppSpace.sm,
                        ),
                        decoration: BoxDecoration(
                          color: p.fill,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Column(
                          children: [
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: AppFont.caption,
                                fontWeight: FontWeight.w600,
                                color: p.muted,
                              ),
                            ),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                value,
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: AppFont.headline,
                                  fontWeight: FontWeight.w800,
                                  color: p.text,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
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
            ],
          ),
        ),
      ),
    );
  }
}
