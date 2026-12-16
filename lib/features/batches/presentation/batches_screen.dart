import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/model_label.dart';
import '../../production/presentation/stage_tiles.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/auth/role.dart';
import '../../../core/auth/session.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/ios_kit.dart' show unbroken;
import '../../../core/widgets/paged_list.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../core/widgets/search_row.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../../../theme/tokens.dart';
import '../../home/presentation/boss_dashboard.dart' show FilialsToday;
import '../data/batch_providers.dart';
import '../domain/batch.dart';
import 'batch_where_chips.dart';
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
      title: 'Ishlar',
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
                    child: Text('Bichuvlar', style: TextStyle(fontSize: 17)),
                  ),
                },
                onValueChanged: (v) => setState(() => _boards = v ?? true),
              ),
            ),
          ),
          if (_boards)
            Expanded(
              child: StageTilesGrid(
                footer: [
                  if (ref.watch(currentUserProvider)?.role == Role.boss)
                    const FilialsToday(),
                ],
              ),
            )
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
                        modelName: batchModel(ref, b.modelId, b.modelName),
                        cutQty: b.cutQty,
                        subtitle: [
                          ?clothColors(b.materials),
                          formatKg(b.totalKg),
                        ].join(' · '),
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
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
                  itemCount: list.length + 1,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpace.sm),
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      final pcs = list.fold(0, (a, b) => a + (b.cutQty ?? 0));
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          unbroken(
                            'Jami: ${list.length} bichuv · '
                            '${groupDigits(pcs)} dona',
                          ),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      );
                    }
                    final b = list[i - 1];
                    final name = batchModel(ref, b.modelId, b.modelName);
                    return BatchTile(
                      card: true,
                      createdAt: b.createdAt,
                      modelName: name,
                      cutQty: b.cutQty,
                      subtitle: clothColors(b.materials),
                      progress: BatchWhereChips(batch: b),
                      onTap: () => context.push('/batches/${b.id}'),
                      onLongPress: readOnly
                          ? null
                          : () => showActionsSheet(
                              context,
                              title: batchLabel(l, name, b.createdAt),
                              actions: [
                                LongPressAction(
                                  label: l.commonDelete,
                                  icon: Icons.delete_outline,
                                  destructive: true,
                                  onTap: () async {
                                    if (!await confirmDelete(
                                      context,
                                      l.batchWhat(
                                        batchLabel(l, name, b.createdAt),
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

/// Partiya qatori: model nomi (katta, birinchi), bichilgan dona va
/// "hozir qayerda" chiplari.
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
    this.card = false,
  });

  /// Alohida oq karta (guruh ro'yxatidan tashqarida).
  final bool card;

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
    final d = parseApiDate(createdAt)?.toLocal() ?? DateTime.now();
    final tile = InkWell(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    modelName ?? l.batchNewCut,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: modelName == null ? theme.colorScheme.error : null,
                    ),
                  ),
                ),
                if (cutQty != null) ...[
                  const SizedBox(width: AppSpace.md),
                  Text(
                    l.qtyPcs(groupDigits(cutQty!)),
                    style: theme.textTheme.titleLarge,
                  ),
                ],
              ],
            ),
            Text(
              unbroken(
                ['${d.day}-${monthName(d.month)}', ?subtitle].join(' · '),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (progress != null) ...[const SizedBox(height: 8), progress!],
          ],
        ),
      ),
    );
    if (!card) return tile;
    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: tile,
    );
  }
}

/// Bichuv modeli rangi bilan: "1103, ko'k". Model tanlanmagan — `null`.
String? batchModel(WidgetRef ref, int? modelId, String? name) =>
    name == null ? null : ref.watch(modelLabelProvider)(modelId, name);

/// Ishlatilgan mato ranglari: "Mato: oq, qizil". Yozilmagan bo'lsa `null`.
String? clothColors(List<BatchMaterial> materials) {
  final colors = {
    for (final m in materials)
      if ((m.color ?? '').trim().isNotEmpty) m.color!.trim(),
  };
  return colors.isEmpty ? null : 'Mato: ${colors.join(', ')}';
}

/// Ishning nomi: "Kofta qizil · 14-dekabr" (model tanlanmagan bo'lsa
/// "Yangi bichuv · 14-dekabr"). "Partiya" so'zi ishlatilmaydi.
String batchLabel(AppL10n l, String? modelName, String createdAt) {
  final d = parseApiDate(createdAt)?.toLocal() ?? DateTime.now();
  return '${modelName ?? l.batchNewCut} · ${d.day}-${monthName(d.month)}';
}
