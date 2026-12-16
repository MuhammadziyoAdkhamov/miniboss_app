import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/idempotency.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/banners.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../theme/stage_style.dart';
import '../../batches/presentation/new_batch_screen.dart';
import '../data/production_repository.dart';
import '../domain/production.dart';
import 'production_sheets.dart';

/// Bo'lim ekrani: bo'lim hodimlari va ulardagi ish
/// (berildi → jarayonda → bajarildi).
class StageBoardScreen extends ConsumerStatefulWidget {
  const StageBoardScreen({super.key, required this.stage});

  final Stage stage;

  @override
  ConsumerState<StageBoardScreen> createState() => _StageBoardScreenState();
}

class _StageBoardScreenState extends ConsumerState<StageBoardScreen> {
  bool _all = false;

  Stage get stage => widget.stage;

  Future<void> _refresh() async {
    refreshProduction(ref);
    await ref.read(stageBoardProvider(stage).future);
  }

  Future<void> _after(Future<bool> action) async {
    if (await action && mounted) refreshProduction(ref);
  }

  Future<void> _newCut() async {
    final id = await Navigator.of(context)
        .push<int>(MaterialPageRoute(builder: (_) => const NewBatchScreen()));
    refreshProduction(ref);
    if (id != null && mounted) unawaited(context.push('/batches/$id'));
  }

  Future<void> _startCut(WorkerRow w, CutJob j) async {
    try {
      await ref
          .read(productionRepositoryProvider)
          .start(
            stage: Stage.bichuv,
            workerId: w.workerId,
            batchId: j.batchId,
            date: today(),
            key: newIdempotencyKey(),
          );
      if (!mounted) return;
      showSnack(context, 'Jarayonga o\'tdi');
      refreshProduction(ref);
    } catch (e) {
      if (mounted) showFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final readOnly = ref.watch(readOnlyProvider(AppSection.production));
    final board = ref.watch(stageBoardProvider(stage));
    final summary = ref
        .watch(stageSummariesProvider)
        .value
        ?.where((s) => s.stage == stage)
        .firstOrNull;
    final isCut = stage == Stage.bichuv;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            StageBadge(stage, size: 34),
            const SizedBox(width: 10),
            Flexible(child: Text(stage.title)),
          ],
        ),
      ),
      floatingActionButton: readOnly
          ? null
          : FloatingActionButton.extended(
              heroTag: 'board_${stage.api}',
              backgroundColor: stage.color,
              foregroundColor: Colors.white,
              icon: Icon(
                isCut ? CupertinoIcons.add : CupertinoIcons.arrow_right_circle,
              ),
              label: Text(
                isCut ? 'Yangi bichuv' : 'Ish berish',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: isCut
                  ? _newCut
                  : () => _after(showGiveSheet(context, stage: stage)),
            ),
      body: Column(
        children: [
          const OfflineBanner(),
          if (readOnly) const ReadOnlyBanner(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: AsyncBody<List<WorkerRow>>(
                value: board,
                onRetry: _refresh,
                data: (rows) {
                  final busy = rows.where((r) => r.hasWork).toList();
                  final shown = _all ? rows : busy;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
                    children: [
                      _Summary(stage: stage, s: summary),
                      const SizedBox(height: 16),
                      if (!isCut)
                        _WaitingCard(stage: stage, readOnly: readOnly),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Hodimlar',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          Text(
                            'Hammasi',
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          const SizedBox(width: 6),
                          CupertinoSwitch(
                            value: _all,
                            activeTrackColor: stage.color,
                            onChanged: (v) => setState(() => _all = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (shown.isEmpty)
                        _Empty(
                          stage: stage,
                          hint: rows.isEmpty
                              ? '${stage.position} lavozimida faol hodim yo\'q. '
                                    'Hodimlar bo\'limida qo\'shing.'
                              : 'Pastdagi "${isCut ? 'Yangi bichuv' : 'Ish berish'}" '
                                    'tugmasini bosing yoki hamma hodimni '
                                    'ko\'rish uchun "Hammasi" ni yoqing',
                        ),
                      for (final w in shown)
                        _WorkerCard(
                          stage: stage,
                          w: w,
                          readOnly: readOnly,
                          onGive: () => _after(
                            showGiveSheet(
                              context,
                              stage: stage,
                              workerId: w.workerId,
                            ),
                          ),
                          onStart: () => _after(
                            showStartSheet(context, stage: stage, worker: w),
                          ),
                          onDone: () => _after(
                            showFinishSheet(context, stage: stage, worker: w),
                          ),
                          onUndo: () => _after(
                            showUndoSheet(context, stage: stage, worker: w),
                          ),
                          onStartCut: (j) => _startCut(w, j),
                          onOpenCut: (j) async {
                            await context.push('/batches/${j.batchId}');
                            refreshProduction(ref);
                          },
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.stage, required this.s});

  final Stage stage;
  final StageSummary? s;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final items = [
      ('Kutmoqda', s?.waiting, scheme.onSurface),
      ('Berildi', s?.given, AppStatColors.given),
      ('Jarayonda', s?.inProcess, stage.color),
      ('Bugun', s?.doneToday, AppStatColors.done),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  FittedBox(
                    child: Text(
                      items[i].$2 == null ? '—' : groupDigits(items[i].$2!),
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                        color: items[i].$3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    child: Text(
                      items[i].$1,
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(fontSize: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Sariq — berilgan, yashil — bajarilgan (hamma joyda bir xil).
abstract final class AppStatColors {
  static const given = Color(0xFFFF9500);
  static const done = Color(0xFF34C759);
}

/// Bo'limda hech kimga berilmagan ish, model bo'yicha.
class _WaitingCard extends ConsumerWidget {
  const _WaitingCard({required this.stage, required this.readOnly});

  final Stage stage;
  final bool readOnly;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(stageWaitingProvider(stage)).value ?? const [];
    if (list.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Kutayotgan ish', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              children: [
                for (var i = 0; i < list.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 16),
                  ListTile(
                    minTileHeight: 60,
                    title: Text(
                      list[i].label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      '${groupDigits(list[i].qty)} dona',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (!readOnly) ...[
                          FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: stage.color,
                              minimumSize: const Size(0, 44),
                            ),
                            onPressed: () async {
                              if (await showGiveSheet(
                                context,
                                stage: stage,
                                modelId: list[i].modelId,
                              )) {
                                refreshProduction(ref);
                              }
                            },
                            child: const Text('Berish'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkerCard extends StatelessWidget {
  const _WorkerCard({
    required this.stage,
    required this.w,
    required this.readOnly,
    required this.onGive,
    required this.onStart,
    required this.onDone,
    required this.onUndo,
    required this.onStartCut,
    required this.onOpenCut,
  });

  final Stage stage;
  final WorkerRow w;
  final bool readOnly;
  final VoidCallback onGive;
  final VoidCallback onStart;
  final VoidCallback onDone;
  final VoidCallback onUndo;
  final void Function(CutJob) onStartCut;
  final void Function(CutJob) onOpenCut;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCut = stage == Stage.bichuv;
    final held = w.given + w.inProcess;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: stage.color,
                  foregroundColor: Colors.white,
                  child: Text(
                    w.fullName.isEmpty ? '?' : w.fullName[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    w.fullName,
                    style: theme.textTheme.titleLarge,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (!readOnly && !isCut && held > 0)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                      minimumSize: const Size(0, 48),
                    ),
                    icon: const Icon(CupertinoIcons.arrow_uturn_left, size: 20),
                    label: const Text('Qaytarish'),
                    onPressed: onUndo,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _num(context, 'Berildi', w.given, AppStatColors.given),
                _num(context, 'Jarayonda', w.inProcess, stage.color),
                _num(context, 'Bajardi', w.done, AppStatColors.done),
              ],
            ),
            if (isCut && w.givenKg != null && w.givenKg != '0')
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  'Berilgan mato: ${formatKg(w.givenKg!)}',
                  style: theme.textTheme.bodyLarge,
                ),
              ),
            if (!isCut && w.heldByModel.isNotEmpty) ...[
              const SizedBox(height: 10),
              for (final m in w.heldByModel)
                _ModelLine(
                  label: m.label,
                  given: w.givenByModel
                      .where((e) => e.modelId == m.modelId)
                      .fold(0, (a, e) => a + e.qty),
                  inProcess: w.inProcessByModel
                      .where((e) => e.modelId == m.modelId)
                      .fold(0, (a, e) => a + e.qty),
                ),
            ],
            if (isCut)
              for (final j in w.cutJobs)
                _CutLine(
                  job: j,
                  readOnly: readOnly,
                  onStart: () => onStartCut(j),
                  onOpen: () => onOpenCut(j),
                ),
            if (!readOnly && !isCut) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (w.given > 0) ...[
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          foregroundColor: stage.color,
                          side: BorderSide(color: stage.color, width: 1.5),
                          textStyle: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: onStart,
                        child: const FittedBox(child: Text('Boshladi')),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  if (held > 0) ...[
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(52),
                          backgroundColor: stage.color,
                          textStyle: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: onDone,
                        child: const FittedBox(child: Text('Bajarildi')),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        minimumSize: const Size.fromHeight(52),
                        foregroundColor: stage.color,
                        textStyle: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: onGive,
                      child: const FittedBox(child: Text('+ Ish berish')),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _num(BuildContext context, String label, int v, Color color) =>
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontSize: 15),
            ),
            Text(
              groupDigits(v),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: v == 0 ? Theme.of(context).colorScheme.outline : color,
              ),
            ),
          ],
        ),
      );
}

class _ModelLine extends StatelessWidget {
  const _ModelLine({
    required this.label,
    required this.given,
    required this.inProcess,
  });

  final String label;
  final int given;
  final int inProcess;

  @override
  Widget build(BuildContext context) {
    final parts = [
      if (inProcess > 0) '${groupDigits(inProcess)} jarayonda',
      if (given > 0) '${groupDigits(given)} berildi',
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          const Icon(CupertinoIcons.tag, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyLarge,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            parts.join(' · '),
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}

class _CutLine extends StatelessWidget {
  const _CutLine({
    required this.job,
    required this.readOnly,
    required this.onStart,
    required this.onOpen,
  });

  final CutJob job;
  final bool readOnly;
  final VoidCallback onStart;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final model = job.modelName ?? 'Model tanlanmagan';
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${job.code} · $model',
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    [
                      formatKg(job.kg),
                      if (job.cutQty > 0)
                        '${groupDigits(job.cutQty)} dona bichildi',
                      job.started ? 'jarayonda' : 'boshlanmagan',
                    ].join(' · '),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (!readOnly && !job.started)
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  foregroundColor: Stage.bichuv.color,
                ),
                onPressed: onStart,
                child: const Text('Boshladi'),
              )
            else
              FilledButton(
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: Stage.bichuv.color,
                ),
                onPressed: onOpen,
                child: const Text('Ochish'),
              ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.stage, required this.hint});

  final Stage stage;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
      child: Column(
        children: [
          Icon(stage.icon, color: stage.color, size: 56),
          const SizedBox(height: 12),
          const Text(
            "Hodimlarda hozir ish yo'q",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: muted),
          ),
        ],
      ),
    );
  }
}
