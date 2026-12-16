import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/banners.dart';
import '../../../core/widgets/ios_kit.dart' show AppCard, unbroken;
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart';
import '../../../theme/tokens.dart';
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

  @override
  Widget build(BuildContext context) {
    final readOnly = ref.watch(readOnlyProvider(AppSection.production));
    final board = ref.watch(stageBoardProvider(stage));
    final summary = ref
        .watch(stageSummariesProvider)
        .value
        ?.where((s) => s.stage == stage)
        .firstOrNull;
    final earned = ref.watch(stageEarningsProvider(stage)).value;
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
        actions: const [WorkHelpButton()],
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
                  // Ishi borlar tepada, ichida ism bo'yicha (server tartibi).
                  final shown = [
                    ...rows.where((r) => r.hasWork),
                    ...rows.where((r) => !r.hasWork),
                  ];
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
                    children: [
                      _Summary(stage: stage, s: summary),
                      const SizedBox(height: 16),
                      if (!isCut)
                        _WaitingCard(stage: stage, readOnly: readOnly),
                      Text(
                        'Hodimlar',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      if (shown.isEmpty)
                        _Empty(stage: stage)
                      else
                        Material(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(18),
                          clipBehavior: Clip.antiAlias,
                          child: Column(
                            children: [
                              for (var i = 0; i < shown.length; i++) ...[
                                if (i > 0) const Divider(height: 1, indent: 76),
                                _WorkerTile(
                                  stage: stage,
                                  w: shown[i],
                                  earned: earned?[shown[i].workerId] ?? 0,
                                  onTap: () => context.push(
                                    '/batches/stage/${stage.api}'
                                    '/worker/${shown[i].workerId}',
                                  ),
                                ),
                              ],
                            ],
                          ),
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
      ('Bugun tayyor', s?.doneToday, AppStatColors.done),
    ];
    // 2×2: to'rtta son bir xil kattalikda, yorlig'i yonida.
    Widget cell((String, int?, Color) e) => Expanded(
      child: AppCard(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.md,
          vertical: AppSpace.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              e.$1,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFont.body,
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                e.$2 == null ? '…' : groupDigits(e.$2!),
                style: TextStyle(
                  fontSize: AppFont.headlineLarge,
                  fontWeight: FontWeight.w800,
                  color: context.inkOf(e.$3),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ),
    );
    return Column(
      children: [
        Row(
          children: [
            cell(items[0]),
            const SizedBox(width: AppSpace.sm),
            cell(items[1]),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        Row(
          children: [
            cell(items[2]),
            const SizedBox(width: AppSpace.sm),
            cell(items[3]),
          ],
        ),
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
                              minimumSize: const Size(0, kMinTap),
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

/// Hodim qatori: ism, qo'lidagi ish, bugungi dona va pul.
class _WorkerTile extends StatelessWidget {
  const _WorkerTile({
    required this.stage,
    required this.w,
    required this.earned,
    required this.onTap,
  });

  final Stage stage;
  final WorkerRow w;

  /// Bugungi ish haqi, so'm.
  final int earned;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;
    // Bichuvchida dona emas, ochiq bichuvlar soni.
    final isCut = stage == Stage.bichuv;
    final held = isCut ? w.cutJobs.length : w.given + w.inProcess;
    return ListTile(
      minTileHeight: 76,
      onTap: onTap,
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: stage.color,
        foregroundColor: Colors.white,
        child: Text(
          w.fullName.isEmpty ? '?' : w.fullName[0].toUpperCase(),
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
      ),
      title: Text(
        w.fullName,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        w.done > 0
            ? unbroken(
                'Bugun ${groupDigits(w.done)} dona'
                '${earned > 0 ? '\n${formatSum(earned)}' : ''}',
              )
            : 'Bugun ish yozilmagan',
        style: const TextStyle(fontSize: 16),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                groupDigits(held),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: held == 0 ? outline : stage.color,
                ),
              ),
              Text(
                isCut ? 'bichuv' : "qo'lida",
                style: const TextStyle(fontSize: 15),
              ),
            ],
          ),
          const SizedBox(width: 6),
          Icon(CupertinoIcons.chevron_forward, size: 20, color: outline),
        ],
      ),
    );
  }
}

/// "i": so'zlarning qisqa ma'nosi.
class WorkHelpButton extends StatelessWidget {
  const WorkHelpButton({super.key});

  static const _items = [
    ('Kutmoqda', "Bo'limga kelgan, hali hech kimga berilmagan ish."),
    ('Berildi', 'Hodimga berilgan, u hali boshlamagan ish.'),
    ('Jarayonda', 'Hodim hozir qilayotgan ish.'),
    ('Bajarilgan', 'Hodim tugatgan ish. Pul shundan hisoblanadi.'),
  ];

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Izoh',
    icon: const Icon(CupertinoIcons.info_circle, size: 26),
    onPressed: () => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (title, text) in _items) ...[
                Text(title, style: Theme.of(ctx).textTheme.titleLarge),
                Text(text, style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 14),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _Empty extends StatelessWidget {
  const _Empty({required this.stage});

  final Stage stage;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 8),
    child: Column(
      children: [
        Icon(stage.icon, color: stage.color, size: 56),
        const SizedBox(height: 12),
        Text(
          "${stage.position} lavozimida faol hodim yo'q. "
          "Hodimlar bo'limida qo'shing.",
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18),
        ),
      ],
    ),
  );
}
