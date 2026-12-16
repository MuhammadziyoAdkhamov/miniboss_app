import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/model_label.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/auth/role.dart';
import '../../../core/auth/session.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/kg.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/banners.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/fields.dart';
import '../../../core/widgets/ios_kit.dart' show Pill, ValueLine, unbroken;
import '../../../core/widgets/paged_list.dart';
import '../../../core/widgets/photo_pick.dart';
import '../../../data/repositories.dart';
import '../../../l10n/app_localizations.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart';
import '../../../theme/tokens.dart';
import '../../models/domain/garment_model.dart';
import '../data/batch_providers.dart';
import '../domain/batch.dart';
import 'batches_screen.dart';
import '../../production/data/production_repository.dart';
import '../../../core/widgets/paged_query.dart';
import 'cut_parts_card.dart';
import 'stage_sheets.dart';

/// Partiya sahifasi: 8 bosqich, Bajarildi/Brak, tarix, tannarx (TZ 6.7, 6.14).
class BatchDetailScreen extends ConsumerWidget {
  const BatchDetailScreen({super.key, required this.id});

  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final value = ref.watch(batchDetailProvider(id));
    final readOnly = ref.watch(readOnlyProvider(AppSection.production));
    final isBoss = ref.watch(currentUserProvider)?.role == Role.boss;
    Future<void> reload() async {
      ref.invalidate(batchDetailProvider(id));
      ref.invalidate(openBatchesProvider);
      ref.invalidate(todayDoneProvider);
      // Bosh sahifa va bo'lim ekranlari ham yangilansin.
      refreshProduction(ref);
      invalidateLists(ref);
    }

    final b = value.value;
    return Scaffold(
      appBar: AppBar(
        title: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            b == null
                ? l.sectionProduction
                : b.modelName == null
                ? l.batchNewCut
                : ref.watch(modelLabelProvider)(b.modelId, b.modelName!),
          ),
        ),
        actions: [
          if (b != null && !readOnly)
            PopupMenuButton<String>(
              onSelected: (v) async {
                if (v == 'model') {
                  await _changeModel(context, ref, b);
                } else if (v == 'note') {
                  await _editNote(context, ref, b);
                } else if (v == 'delete') {
                  await _delete(context, ref, b);
                  return;
                } else if (v == 'overhead') {
                  await _overhead(context, ref, b);
                }
                await reload();
              },
              itemBuilder: (_) => [
                if (b.modelId != null)
                  PopupMenuItem(
                    value: 'model',
                    child: Text(l.batchChangeModel),
                  ),
                PopupMenuItem(value: 'note', child: Text(l.batchEditNote)),
                if (isBoss)
                  PopupMenuItem(value: 'overhead', child: Text(l.costOverhead)),
                // Bichilgandan keyin o'chirib bo'lmaydi (server ham rad etadi).
                if ((b.cutQty ?? 0) == 0)
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      l.commonDelete,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
      body: Column(
        children: [
          const OfflineBanner(),
          if (readOnly) const ReadOnlyBanner(),
          Expanded(
            child: AsyncBody<BatchDetail>(
              value: value,
              onRetry: reload,
              data: (b) => RefreshIndicator(
                onRefresh: () => ref.refresh(batchDetailProvider(id).future),
                child: Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 820),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                      children: [
                        _Header(batch: b),
                        const SizedBox(height: 12),
                        _BatchPhoto(
                          batch: b,
                          readOnly: readOnly,
                          onChanged: reload,
                        ),
                        if (b.modelId != null)
                          CutPartsCard(
                            batch: b,
                            readOnly: readOnly || b.isDone,
                          ),
                        for (final s in Stage.values)
                          _StageCard(
                            batch: b,
                            stage: s,
                            readOnly: readOnly || b.isDone,
                            onChanged: reload,
                          ),
                        if (isBoss && b.cost != null) ...[
                          const SizedBox(height: 8),
                          _CostCard(
                            cost: b.cost!,
                            onOverhead: readOnly
                                ? null
                                : () async {
                                    await _overhead(context, ref, b);
                                    await reload();
                                  },
                          ),
                        ],
                        const SizedBox(height: 16),
                        _History(
                          batch: b,
                          readOnly: readOnly,
                          onChanged: reload,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _changeModel(
    BuildContext context,
    WidgetRef ref,
    BatchDetail b,
  ) async {
    final l = AppL10n.of(context);
    final models = await ref.read(activeModelsProvider.future);
    if (!context.mounted) return;
    final picked = await showModalBottomSheet<GarmentModel>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final m in models)
              ListTile(
                minTileHeight: 56,
                title: Text(m.name),
                subtitle: m.color == null ? null : Text(m.color!),
                selected: m.id == b.modelId,
                onTap: () => Navigator.pop(ctx, m),
              ),
          ],
        ),
      ),
    );
    if (picked == null || !context.mounted) return;
    await runAction(
      context,
      () => ref.read(batchesRepositoryProvider).patch(b.id, {
        'model_id': picked.id,
      }),
      success: l.commonSaved,
    );
  }

  Future<void> _editNote(
    BuildContext context,
    WidgetRef ref,
    BatchDetail b,
  ) async {
    final l = AppL10n.of(context);
    final text = await askText(context, l.commonNote, b.note ?? '');
    if (text == null || !context.mounted) return;
    await runAction(
      context,
      () => ref.read(batchesRepositoryProvider).patch(b.id, {'note': text}),
      success: l.commonSaved,
    );
  }

  /// Bichuv o'chsa mato omborga qaytadi.
  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    BatchDetail b,
  ) async {
    final l = AppL10n.of(context);
    final yes = await confirmDelete(
      context,
      batchLabel(l, b.modelName, b.createdAt),
    );
    if (!yes || !context.mounted) return;
    final ok = await runAction(
      context,
      () => ref.read(batchesRepositoryProvider).delete(b.id),
      success: "O'chirildi, mato omborga qaytdi",
    );
    if (!ok) return;
    ref.invalidate(openBatchesProvider);
    refreshProduction(ref);
    invalidateLists(ref);
    if (context.mounted) Navigator.of(context).pop();
  }

  Future<void> _overhead(
    BuildContext context,
    WidgetRef ref,
    BatchDetail b,
  ) async {
    final l = AppL10n.of(context);
    final text = await askText(
      context,
      l.costOverheadHint,
      '${b.cost?.overheadUnitUzs ?? 0}',
      number: true,
    );
    final v = text == null ? null : parseIntInput(text);
    if (v == null || !context.mounted) return;
    await runAction(
      context,
      () => ref.read(batchesRepositoryProvider).setOverhead(b.id, v),
      success: l.commonSaved,
    );
  }
}

/// Matn yoki son so'raydigan oddiy oyna.
Future<String?> askText(
  BuildContext context,
  String label,
  String initial, {
  bool number = false,
}) {
  final l = AppL10n.of(context);
  final ctrl = TextEditingController(text: initial);
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(label),
      content: TextField(
        controller: ctrl,
        autofocus: true,
        keyboardType: number ? TextInputType.number : TextInputType.text,
        inputFormatters: number ? [digitsOnly] : null,
        maxLines: number ? 1 : 3,
        style: const TextStyle(fontSize: 18),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(l.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
          child: Text(l.commonSave),
        ),
      ],
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.batch});

  final BatchDetail batch;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final theme = Theme.of(context);
    final b = batch;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Model nomi ekran sarlavhasida turibdi, bu yerda takrorlanmaydi.
            if (b.modelName == null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.sm),
                child: Text(
                  l.batchNoModel,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: Pill(
                b.isDone
                    ? l.batchStatusDone
                    : ((b.cutQty ?? 0) == 0
                          ? l.batchStatusCutting
                          : l.batchStatusProgress),
                color: b.isDone
                    ? context.appPalette.success
                    : context.appPalette.accent,
              ),
            ),
            const SizedBox(height: AppSpace.sm),
            ValueLine(
              l.batchCut,
              b.cutQty == null ? '—' : l.qtyPcs(groupDigits(b.cutQty!)),
              strong: true,
            ),
            ValueLine(l.batchKg, formatKg(b.totalKg)),
            ValueLine(
              l.commonDate,
              formatDate(
                parseApiDate(b.createdAt)?.toLocal() ?? DateTime.now(),
              ),
            ),
            for (final m in b.materials)
              ValueLine(
                '${m.name}${m.color == null ? '' : ', ${m.color}'}',
                formatKg(m.kg),
              ),
            if ((b.note ?? '').isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                '${l.commonNote}: ${b.note}',
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StageCard extends ConsumerWidget {
  const _StageCard({
    required this.batch,
    required this.stage,
    required this.readOnly,
    required this.onChanged,
  });

  final BatchDetail batch;
  final Stage stage;
  final bool readOnly;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final theme = Theme.of(context);
    final st = batch.stateOf(stage);
    final noModel = batch.modelId == null;
    final skipped =
        !noModel &&
        (st == null || (stage != Stage.bichuv && st.waiting == null));
    final locked = noModel && stage != Stage.bichuv;
    final waiting = st?.waiting ?? 0;
    final canDone =
        !readOnly &&
        !skipped &&
        !locked &&
        (stage == Stage.bichuv || waiting > 0);
    final canBrak =
        !readOnly &&
        !skipped &&
        !locked &&
        stage != Stage.bichuv &&
        waiting > 0;
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: skipped || locked
            ? BorderSide.none
            : BorderSide(
                color: stage.color.withValues(alpha: 0.35),
                width: 1.5,
              ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StageBadge(stage, enabled: !skipped && !locked),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    stage.title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: skipped || locked ? kSkippedStageColor : null,
                    ),
                  ),
                ),
                if (skipped)
                  Text(
                    l.stageSkipped,
                    style: const TextStyle(color: kSkippedStageColor),
                  ),
              ],
            ),
            if (!skipped && !locked) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  _num(
                    theme,
                    l.stageDone,
                    st?.done ?? 0,
                    context.inkOf(stage.color),
                  ),
                  if (stage != Stage.bichuv)
                    _num(
                      theme,
                      l.stageWaiting,
                      waiting,
                      theme.colorScheme.onSurface,
                    ),
                  if (stage != Stage.bichuv)
                    _num(
                      theme,
                      l.stageBrak,
                      st?.brak ?? 0,
                      theme.colorScheme.error,
                    ),
                ],
              ),
            ],
            if (locked)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(l.batchNoModel, style: theme.textTheme.bodySmall),
              ),
            if (canDone || canBrak) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  if (canDone)
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: stage.color,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(56),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: const Icon(Icons.check),
                        label: Text(l.stageDoneButton),
                        onPressed: () async {
                          final ok = await showDoneSheet(
                            context,
                            batch: batch,
                            stage: stage,
                          );
                          if (ok) await onChanged();
                        },
                      ),
                    ),
                  if (canDone && canBrak) const SizedBox(width: 10),
                  if (canBrak)
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: theme.colorScheme.error,
                          minimumSize: const Size.fromHeight(56),
                          textStyle: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: const Icon(Icons.report_gmailerrorred),
                        label: Text(l.stageBrakButton),
                        onPressed: () async {
                          final ok = await showDefectSheet(
                            context,
                            batch: batch,
                            stage: stage,
                          );
                          if (ok) await onChanged();
                        },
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

  Widget _num(ThemeData theme, String label, int v, Color color) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodyMedium),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            groupDigits(v),
            maxLines: 1,
            style: TextStyle(
              fontSize: AppFont.headlineLarge,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    ),
  );
}

class _CostCard extends StatelessWidget {
  const _CostCard({required this.cost, this.onOverhead});

  final BatchCost cost;
  final VoidCallback? onOverhead;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.costTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            ValueLine(l.costMaterialUnit, formatSum(cost.materialUnitUzs)),
            for (final s in cost.stages)
              ValueLine(s.name, formatSum(s.unitUzs)),
            ValueLine(l.costWagesUnit, formatSum(cost.wagesUnitUzs)),
            ValueLine(l.costOverheadUnit, formatSum(cost.overheadUnitUzs)),
            const Divider(),
            ValueLine(l.costUnit, formatSum(cost.unitCostUzs), strong: true),
            const Divider(),
            ValueLine(l.costProduced, l.qtyPcs(groupDigits(cost.producedQty))),
            ValueLine(l.costSold, l.qtyPcs(groupDigits(cost.soldQty))),
            ValueLine(
              l.costAvailable,
              l.qtyPcs(groupDigits(cost.availableQty)),
            ),
            if (onOverhead != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.add),
                label: Text(l.costOverhead),
                onPressed: onOverhead,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Bosqich yozuvlari tarixi: bosib turib tahrirlash/o'chirish.
class _History extends ConsumerWidget {
  const _History({
    required this.batch,
    required this.readOnly,
    required this.onChanged,
  });

  final BatchDetail batch;
  final bool readOnly;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final theme = Theme.of(context);
    final rows = <({String date, Widget tile})>[];
    for (final w in batch.works) {
      rows.add((
        date: w.date,
        tile: ListTile(
          leading: StageBadge(w.kind, size: 32),
          title: Text(
            unbroken(
              '${w.workerName ?? '#${w.workerId}'} · '
              '${l.qtyPcs(groupDigits(w.qty))}',
            ),
          ),
          subtitle: Text(
            unbroken(
              '${w.kind.title} · ${formatDate(DateTime.parse(w.date))}\n'
              '${formatSum(w.amountUzs)}',
            ),
          ),
          onLongPress: readOnly
              ? null
              : () => showActionsSheet(
                  context,
                  title: w.workerName,
                  actions: [
                    LongPressAction(
                      label: l.commonEdit,
                      icon: Icons.edit_outlined,
                      onTap: () async {
                        final ok = await showEditWorkSheet(context, work: w);
                        if (ok) await onChanged();
                      },
                    ),
                    LongPressAction(
                      label: l.commonDelete,
                      icon: Icons.delete_outline,
                      destructive: true,
                      onTap: () async {
                        if (!await confirmDelete(
                          context,
                          l.workWhat(w.workerName ?? '', w.qty),
                        )) {
                          return;
                        }
                        if (!context.mounted) return;
                        final ok = await runAction(
                          context,
                          () => ref
                              .read(batchesRepositoryProvider)
                              .deleteWork(w.id),
                          success: l.commonSaved,
                        );
                        if (ok) await onChanged();
                      },
                    ),
                  ],
                ),
        ),
      ));
    }
    for (final d in batch.defects) {
      rows.add((
        date: d.date,
        tile: ListTile(
          leading: Icon(
            Icons.report_gmailerrorred,
            color: theme.colorScheme.error,
          ),
          title: Text('${l.stageBrak}: ${l.qtyPcs(groupDigits(d.qty))}'),
          subtitle: Text(
            '${d.kind.title} · ${formatDate(DateTime.parse(d.date))}'
            '${(d.note ?? '').isEmpty ? '' : ' · ${d.note}'}',
          ),
          onLongPress: readOnly
              ? null
              : () => showActionsSheet(
                  context,
                  actions: [
                    LongPressAction(
                      label: l.commonDelete,
                      icon: Icons.delete_outline,
                      destructive: true,
                      onTap: () async {
                        if (!await confirmDelete(
                          context,
                          l.defectWhat(d.qty),
                        )) {
                          return;
                        }
                        if (!context.mounted) return;
                        final ok = await runAction(
                          context,
                          () => ref
                              .read(batchesRepositoryProvider)
                              .deleteDefect(d.id),
                          success: l.commonSaved,
                        );
                        if (ok) await onChanged();
                      },
                    ),
                  ],
                ),
        ),
      ));
    }
    rows.sort((a, b) => b.date.compareTo(a.date));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.batchHistory, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (rows.isEmpty)
          Text(l.batchHistoryEmpty, style: theme.textTheme.bodyMedium)
        else
          Card(
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  if (i > 0) const Divider(height: 1, indent: 64),
                  rows[i].tile,
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Bichuv rasmi: bosilsa butun ekranda, bosib turilsa almashtirish yoki
/// olib tashlash. Rasm yo'q bo'lsa — "Rasm qo'yish" tugmasi.
class _BatchPhoto extends ConsumerWidget {
  const _BatchPhoto({
    required this.batch,
    required this.readOnly,
    required this.onChanged,
  });

  final BatchDetail batch;
  final bool readOnly;
  final Future<void> Function() onChanged;

  Future<void> _upload(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    final bytes = await pickPhoto(source);
    if (bytes == null || !context.mounted) return;
    final ok = await runAction(
      context,
      () => ref.read(batchesRepositoryProvider).uploadPhoto(batch.id, bytes),
      success: 'Rasm saqlandi',
    );
    if (ok) await onChanged();
  }

  Future<void> _remove(BuildContext context, WidgetRef ref) async {
    if (!await confirmDelete(context, 'Bichuv rasmi')) return;
    if (!context.mounted) return;
    final ok = await runAction(
      context,
      () => ref.read(batchesRepositoryProvider).deletePhoto(batch.id),
      success: "O'chirildi",
    );
    if (ok) await onChanged();
  }

  void _menu(BuildContext context, WidgetRef ref, {required bool has}) =>
      showActionsSheet(
        context,
        title: 'Bichuv rasmi',
        actions: [
          LongPressAction(
            label: 'Kamera',
            icon: Icons.photo_camera_outlined,
            onTap: () => _upload(context, ref, ImageSource.camera),
          ),
          LongPressAction(
            label: 'Galereya',
            icon: Icons.photo_library_outlined,
            onTap: () => _upload(context, ref, ImageSource.gallery),
          ),
          if (has)
            LongPressAction(
              label: "O'chirish",
              icon: Icons.delete_outline,
              destructive: true,
              onTap: () => _remove(context, ref),
            ),
        ],
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = absoluteUrl(batch.photoUrl);
    if (url == null) {
      if (readOnly) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: OutlinedButton.icon(
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const Text("Rasm qo'yish"),
          onPressed: () => _menu(context, ref, has: false),
        ),
      );
    }
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        borderRadius: BorderRadius.circular(AppRadius.md),
        clipBehavior: Clip.antiAlias,
        color: scheme.surfaceContainerHighest,
        child: InkWell(
          onTap: () => showPhotoFullscreen(context, url),
          onLongPress: readOnly ? null : () => _menu(context, ref, has: true),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  Icon(Icons.broken_image_outlined, color: scheme.outline),
            ),
          ),
        ),
      ),
    );
  }
}
