import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../production/presentation/stage_tiles.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/paged_list.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../core/widgets/search_row.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../theme/stage_style.dart';
import '../data/batch_providers.dart';
import '../domain/batch.dart';
import 'new_batch_screen.dart';

/// Ishlab chiqarish: partiyalar ro'yxati (TZ 6.7).
class BatchesScreen extends ConsumerStatefulWidget {
  const BatchesScreen({super.key, this.stage});

  /// Bosh ekrandagi plitkadan: shu bosqichda kutayotgan partiyalar.
  final Stage? stage;

  @override
  ConsumerState<BatchesScreen> createState() => _BatchesScreenState();
}

class _BatchesScreenState extends ConsumerState<BatchesScreen> {
  bool _open = true;
  String _q = '';

  /// Tepadagi tanlov: bo'limlar kafeli yoki partiyalar ro'yxati.
  late bool _boards = widget.stage == null;
  late Stage? _stage = widget.stage;

  @override
  void didUpdateWidget(covariant BatchesScreen old) {
    super.didUpdateWidget(old);
    if (old.stage != widget.stage) _stage = widget.stage;
  }

  Future<void> _newBatch() async {
    final id = await Navigator.of(context)
        .push<int>(MaterialPageRoute(builder: (_) => const NewBatchScreen()));
    ref.invalidate(openBatchesProvider);
    invalidateLists(ref);
    if (id != null && mounted) unawaitedGo(context, '/batches/$id');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final filial = ref.watch(selectedFilialProvider);
    return SectionScaffold(
      section: AppSection.production,
      title: l.sectionProduction,
      fab: FloatingActionButton.extended(
        onPressed: _newBatch,
        icon: const Icon(Icons.add),
        label: Text(l.batchNew),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SizedBox(
              width: double.infinity,
              child: CupertinoSlidingSegmentedControl<bool>(
                groupValue: _boards,
                children: const {
                  true: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text("Bo'limlar", style: TextStyle(fontSize: 17)),
                  ),
                  false: Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text('Partiyalar', style: TextStyle(fontSize: 17)),
                  ),
                },
                onValueChanged: (v) => setState(() => _boards = v ?? true),
              ),
            ),
          ),
          if (_boards)
            const Expanded(child: StageTilesGrid())
          else ...[
            SearchBarRow(
              hint: l.batchSearch,
              onChanged: (v) => setState(() => _q = v),
              chips: [
                FilterOption(
                  l.batchOpen,
                  _open,
                  () => setState(() => _open = true),
                ),
                FilterOption(
                  l.batchDone,
                  !_open,
                  () => setState(() {
                    _open = false;
                    _stage = null;
                  }),
                ),
                if (_stage != null)
                  FilterOption(
                    '${_stage!.title} ✕',
                    true,
                    () => setState(() => _stage = null),
                    toggle: true,
                  ),
              ],
            ),
            Expanded(
              child: _open
                  ? _OpenList(q: _q, stage: _stage, onNew: _newBatch)
                  : QueryList<Batch>(
                      query: PagedQuery('/batches', {
                        'status': 'done',
                        'q': _q,
                        'filial_id': filial,
                      }, Batch.fromJson),
                      empty: EmptyState(text: l.batchEmptyDone),
                      itemBuilder: (context, b) => BatchTile(
                        createdAt: b.createdAt,
                        modelName: b.modelName,
                        cutQty: b.cutQty,
                        subtitle: formatKg(b.totalKg),
                        onTap: () => context.push('/batches/${b.id}'),
                      ),
                    ),
            ),
          ],
        ],
      ),
    );
  }
}

void unawaitedGo(BuildContext context, String path) => context.push(path);

class _OpenList extends ConsumerWidget {
  const _OpenList({required this.q, required this.stage, required this.onNew});

  final String q;
  final Stage? stage;
  final VoidCallback onNew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final value = ref.watch(openBatchesProvider);
    final readOnly = ref.watch(readOnlyProvider(AppSection.production));
    Future<void> refresh() async {
      ref.invalidate(openBatchesProvider);
      try {
        await ref.read(openBatchesProvider.future);
      } catch (_) {}
    }

    return AsyncBody<List<BatchDetail>>(
      value: value,
      onRetry: refresh,
      data: (all) {
        final query = q.toLowerCase();
        final list = all.where((b) {
          if (stage != null && !batchWaitingAt(b, stage!)) return false;
          if (query.isEmpty) return true;
          return b.code.toLowerCase().contains(query) ||
              (b.modelName ?? '').toLowerCase().contains(query);
        }).toList();
        return RefreshIndicator(
          onRefresh: refresh,
          child: list.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    SizedBox(
                      height: 360,
                      child: EmptyState(
                        text: l.batchEmptyOpen,
                        actionLabel: readOnly ? null : l.batchNew,
                        onAction: readOnly ? null : onNew,
                      ),
                    ),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 96),
                  itemCount: list.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 1, indent: 16),
                  itemBuilder: (context, i) {
                    final b = list[i];
                    return BatchTile(
                      createdAt: b.createdAt,
                      modelName: b.modelName,
                      cutQty: b.cutQty,
                      progress: StageCells(batch: b),
                      onTap: () => context.push('/batches/${b.id}'),
                      onLongPress: readOnly
                          ? null
                          : () => showActionsSheet(
                              context,
                              title: batchLabel(l, b.modelName, b.createdAt),
                              actions: [
                                LongPressAction(
                                  label: l.commonDelete,
                                  icon: Icons.delete_outline,
                                  destructive: true,
                                  onTap: () async {
                                    if (!await confirmDelete(
                                      context,
                                      l.batchWhat(
                                        batchLabel(l, b.modelName, b.createdAt),
                                      ),
                                    )) {
                                      return;
                                    }
                                    if (!context.mounted) return;
                                    final ok = await runAction(
                                      context,
                                      () => ref
                                          .read(batchesRepositoryProvider)
                                          .delete(b.id),
                                      success: l.commonSaved,
                                    );
                                    if (ok) ref.invalidate(openBatchesProvider);
                                  },
                                ),
                              ],
                            ),
                    );
                  },
                ),
        );
      },
    );
  }
}

/// Partiya qatori: kod, model, bichilgan dona, progress.
class BatchTile extends StatelessWidget {
  const BatchTile({
    super.key,
    required this.createdAt,
    required this.modelName,
    required this.cutQty,
    required this.onTap,
    this.onLongPress,
    this.progress,
    this.subtitle,
  });

  final String createdAt;
  final String? modelName;
  final int? cutQty;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Widget? progress;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    batchLabel(l, modelName, createdAt),
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: modelName == null ? theme.colorScheme.error : null,
                    ),
                  ),
                ),
                if (cutQty != null)
                  Text(
                    l.qtyPcs(groupDigits(cutQty!)),
                    style: theme.textTheme.titleSmall,
                  ),
              ],
            ),
            if (subtitle != null)
              Text(subtitle!, style: theme.textTheme.bodySmall),
            if (progress != null) ...[const SizedBox(height: 8), progress!],
          ],
        ),
      ),
    );
  }
}

/// 8 katakli progress: har katakda shu bosqichda kutayotgan dona.
class StageCells extends StatelessWidget {
  const StageCells({super.key, required this.batch});

  final BatchDetail batch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        for (final s in Stage.values) ...[
          Expanded(child: _cell(theme, s)),
          if (s != Stage.upakovka) const SizedBox(width: 3),
        ],
      ],
    );
  }

  Widget _cell(ThemeData theme, Stage s) {
    final st = batch.stateOf(s);
    final skipped =
        batch.modelId != null &&
        (st == null || (s != Stage.bichuv && st.waiting == null));
    final waiting = s == Stage.bichuv
        ? ((batch.cutQty ?? 0) == 0 ? null : 0)
        : st?.waiting ?? 0;
    final active = (waiting ?? 1) > 0;
    final color = skipped ? kSkippedStageColor : s.color;
    return Tooltip(
      message: s.title,
      child: Container(
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? color : color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: FittedBox(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: active && waiting != null
                ? Text(
                    '$waiting',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  )
                : Icon(s.icon, size: 14, color: active ? Colors.white : color),
          ),
        ),
      ),
    );
  }
}

/// Ishning nomi: "Kofta qizil · 14-dekabr" (model tanlanmagan bo'lsa
/// "Yangi bichuv · 14-dekabr"). "Partiya" so'zi ishlatilmaydi.
String batchLabel(AppL10n l, String? modelName, String createdAt) {
  final d = parseApiDate(createdAt)?.toLocal() ?? DateTime.now();
  return '${modelName ?? l.batchNewCut} · ${d.day}-${monthName(d.month)}';
}
