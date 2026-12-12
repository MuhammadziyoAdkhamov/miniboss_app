import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/models/catalog.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../catalog/presentation/model_info_sheet.dart';
import '../../catalog/presentation/model_photo.dart';
import '../data/work_repository.dart';
import '../domain/work_models.dart';

// Son kiritish oynasi va model tanlash alohida fayllarda; boshqa ekranlar
// avvalgidek shu fayl orqali oladi.
export 'color_qty_sheet.dart' show WorkItemResult, askWorkItem, partTypeId;
export 'model_picker.dart' show askModel;

/// Model kartasi: tarkiblar "+" bilan, pastida son va ish haqi hisobi.
class ModelWorkCard extends StatelessWidget {
  const ModelWorkCard({
    super.key,
    required this.work,
    required this.catalog,
    this.showMoney = false,
    this.onAdd,
    this.onTapItem,
    this.onEditModel,
    this.pendingIds = const {},
    this.passed = const {},
  });

  /// Yozuv id → keyingi bosqichga o'tgan dona (to'q yashil belgi uchun).
  final Map<int, int> passed;

  final ModelWork work;
  final Catalog catalog;
  final bool showMoney;
  final VoidCallback? onAdd;
  final ValueChanged<ColorQty>? onTapItem;
  final VoidCallback? onEditModel;

  /// Serverga hali yetmagan (navbatdagi) yozuvlar — "Yuborilmagan" belgisi bilan.
  final Set<int> pendingIds;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final money = showMoney && work.sum != null;
    return Container(
      padding: const EdgeInsets.all(AppSpace.lg),
      decoration: BoxDecoration(
        color: context.appPalette.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onLongPress: onEditModel == null
                ? null
                : () {
                    HapticFeedback.mediumImpact();
                    onEditModel!();
                  },
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${l.model.toUpperCase()}: ${context.tr(catalog.model(work.modelId))}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: AppFont.title,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                ModelInfoButton(modelId: work.modelId),
                if (onEditModel != null)
                  IconButton(
                    tooltip: l.edit,
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      onEditModel!();
                    },
                    icon: Icon(
                      CupertinoIcons.pencil,
                      size: AppIcon.sm,
                      color: context.appPalette.muted,
                    ),
                  ),
              ],
            ),
          ),
          if (money && work.rate != null && work.earned == null)
            Text(
              l.pieceRate(fmtNum(work.rate)),
              style: TextStyle(
                fontSize: AppFont.body,
                color: context.appPalette.muted,
              ),
            ),
          const SizedBox(height: AppSpace.sm),
          for (var i = 0; i < work.items.length; i++) ...[
            if (i > 0) const Divider(height: AppSpace.lg),
            Row(
              children: [
                Expanded(
                  child: Text(
                    context.tr(_partName(catalog, work.items[i])),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: AppFont.bodyLarge,
                      fontWeight: FontWeight.w600,
                      color: context.appPalette.text,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.md),
                ColorQtyTile(
                  item: work.items[i],
                  catalog: catalog,
                  pending: pendingIds.contains(work.items[i].entryId),
                  passed: passed[work.items[i].entryId] ?? 0,
                  onTap: onTapItem == null
                      ? null
                      : () => onTapItem!(work.items[i]),
                ),
              ],
            ),
          ],
          if (onAdd != null) ...[
            const SizedBox(height: AppSpace.md),
            Align(
              alignment: Alignment.centerRight,
              child: _AddTile(onTap: onAdd!),
            ),
          ],
          const SizedBox(height: AppSpace.md),
          const Divider(),
          Text(
            money && work.rate != null && work.earned == null
                ? l.workFormula(
                    fmtNum(work.rate),
                    work.quantity,
                    fmtNum(work.sum),
                  )
                : money
                ? '${l.workTotal(work.quantity)} · ${somText(context, work.sum!)}'
                : l.workTotal(work.quantity),
            style: TextStyle(
              fontSize: AppFont.bodyLarge,
              fontWeight: FontWeight.w700,
              color: context.appPalette.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Qism nomi: eski yozuvlarda izohga qo'lda yozilgan nom, aks holda katalogdagi
/// qism (bichuvning "20×25=500" qavat izohi nom emas).
String _partName(Catalog c, ColorQty item) {
  final note = item.componentName?.trim() ?? '';
  return note.isNotEmpty &&
          !note.startsWith(userNoteMark) &&
          LayerCalc.parse(note) == null
      ? note
      : c.type(item.typeId);
}

/// Keyingi bosqichga o'tkazilgan qism: to'q yashil.
const _passedGreen = AppColors.deepGreen;

/// Rang katagi: tepada rang nomi, pastda katta son.
class ColorQtyTile extends StatelessWidget {
  const ColorQtyTile({
    super.key,
    required this.item,
    required this.catalog,
    this.onTap,
    this.pending = false,
    this.passed = 0,
  });
  final ColorQty item;
  final Catalog catalog;
  final VoidCallback? onTap;

  /// Keyingi bosqich qabul qilgan dona: hammasi o'tgan bo'lsa katak to'q yashil.
  final int passed;

  /// Internetsiz yozilgan, serverga hali yetmagan yozuv.
  final bool pending;

  @override
  Widget build(BuildContext context) {
    final allPassed = passed > 0 && passed >= item.quantity;
    final color = allPassed
        ? _passedGreen
        : catalog.colorValue(item.colorId) ?? context.appPalette.surface2;
    final dark = allPassed || color.computeLuminance() < 0.45;
    final name = item.colorId == null
        ? '—'
        : context.tr(catalog.color(item.colorId));
    return Material(
      color: allPassed ? _passedGreen : context.appPalette.surface2,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 70,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                color: color,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpace.xxs,
                  horizontal: AppSpace.xs,
                ),
                child: Text(
                  name,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFont.caption,
                    fontWeight: FontWeight.w700,
                    color: dark ? Colors.white : Colors.black,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpace.sm,
                  horizontal: AppSpace.xs,
                ),
                child: FittedBox(
                  child: Text(
                    context.l10n.pcsShort(item.quantity),
                    style: TextStyle(
                      fontSize: AppFont.titleLarge,
                      fontWeight: FontWeight.w700,
                      color: allPassed ? Colors.white : null,
                    ),
                  ),
                ),
              ),
              if (passed > 0 && !allPassed)
                Container(
                  width: double.infinity,
                  color: _passedGreen.withValues(alpha: 0.15),
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.xxs),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      context.l10n.passedPart(passed),
                      style: const TextStyle(
                        fontSize: AppFont.caption,
                        fontWeight: FontWeight.w700,
                        color: _passedGreen,
                      ),
                    ),
                  ),
                ),
              if (item.marker case final m?) _MarkerMark(m),
              if (pending) const _NotSentMark(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Marker rasmi bor: kichik belgi, bosilsa rasm katta ochiladi.
class _MarkerMark extends ConsumerWidget {
  const _MarkerMark(this.marker);
  final String marker;

  @override
  Widget build(BuildContext context, WidgetRef ref) => InkWell(
    onTap: () => showMarkerFull(context, ref, marker),
    child: Container(
      width: double.infinity,
      color: context.appPalette.accent.withValues(alpha: 0.12),
      padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
      child: Icon(
        CupertinoIcons.photo,
        size: AppIcon.sm,
        color: context.appPalette.accent,
      ),
    ),
  );
}

/// Kichik to'q sariq belgi: yozuv navbatda, serverga hali yuborilmagan.
class _NotSentMark extends StatelessWidget {
  const _NotSentMark();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    color: AppColors.orange.withValues(alpha: 0.15),
    padding: const EdgeInsets.symmetric(
      vertical: AppSpace.xxs,
      horizontal: AppSpace.xs,
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Belgi matn balandligida: tor katakda matn kichraymasin.
          const Icon(
            CupertinoIcons.clock,
            size: AppFont.caption,
            color: AppColors.orange,
          ),
          const SizedBox(width: AppSpace.xxs),
          Text(
            context.l10n.notSent,
            style: const TextStyle(
              fontSize: AppFont.caption,
              fontWeight: FontWeight.w700,
              color: AppColors.orange,
            ),
          ),
        ],
      ),
    ),
  );
}

class _AddTile extends StatelessWidget {
  const _AddTile({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: context.l10n.addWork,
    child: Material(
      color: context.appPalette.accent.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: onTap,
        child: Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
          ),
          child: Icon(
            CupertinoIcons.add,
            size: AppIcon.xl,
            color: context.appPalette.accent,
          ),
        ),
      ),
    ),
  );
}

/// Davr ichida ishchining qilgan ishi — model bo'yicha, ranglar qo'shilgan holda.
class WorkBreakdown extends ConsumerWidget {
  const WorkBreakdown({
    super.key,
    required this.workerId,
    required this.from,
    required this.to,
    this.showMoney = true,
  });
  final int workerId;
  final DateTime from;
  final DateTime to;
  final bool showMoney;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(catalogProvider).value;
    final list = ref
        .watch(workerEntriesProvider((workerId: workerId, from: from, to: to)))
        .value;
    if (c == null || list == null) return const LoadingState();
    final works = groupByModel(list, c.rate, merge: true);
    if (works.isEmpty) {
      return Text(
        context.l10n.noWorkYet,
        style: TextStyle(
          fontSize: AppFont.body,
          color: context.appPalette.muted,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final w in works) ...[
          ModelWorkCard(work: w, catalog: c, showMoney: showMoney),
          const SizedBox(height: AppSpace.md),
        ],
      ],
    );
  }
}
