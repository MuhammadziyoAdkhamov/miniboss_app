import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../data/defect_repository.dart';
import '../../../core/theme/tokens.dart';

/// «Braklar»: tuzatilmagan brak ro'yxati (to'g'irlanganda «To'g'irlandi» bosiladi)
/// va to'g'irlanganlar tarixi.
class DefectsScreen extends ConsumerStatefulWidget {
  const DefectsScreen({super.key});

  @override
  ConsumerState<DefectsScreen> createState() => _DefectsScreenState();
}

class _DefectsScreenState extends ConsumerState<DefectsScreen> {
  bool _fixedTab = false;

  Future<void> _fix(WorkEntry e) async {
    final n = await askNumber(
      context,
      title: context.l10n.markFixedAsk,
      initial: e.defects,
    );
    if (n == null || !mounted) return;
    if (n < 1 || n > e.defects) {
      context.toast(context.l10n.defectMax(e.defects));
      return;
    }
    try {
      await ref.read(defectActionsProvider).markFixed(e.id, n);
      if (mounted) context.toast(context.l10n.defectFixedToast);
    } catch (err) {
      if (mounted) context.toastError(err);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final catalog = ref.watch(catalogProvider).value;
    final sub = TextStyle(
      color: context.appPalette.muted,
      fontSize: AppFont.caption,
    );
    final departments = {
      for (final d
          in ref.watch(departmentsProvider).value ?? const <Department>[])
        d.id: d,
    };
    return AppShell(
      title: l.defectsTitle,
      activePath: Routes.defects,
      child: AsyncValueView(
        value: ref.watch(defectEntriesProvider),
        onRetry: () => ref.invalidate(defectEntriesProvider),
        builder: (all) {
          int qty(WorkEntry e) => _fixedTab ? e.repaired : e.defects;
          final rows = all.where((e) => qty(e) > 0).toList();
          final total = rows.fold<int>(0, (s, e) => s + qty(e));
          final tone = _fixedTab
              ? context.appPalette.success
              : context.appPalette.danger;
          return PageList(
            onRefresh: () => ref.invalidate(defectEntriesProvider),
            children: [
              SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<bool>(
                  groupValue: _fixedTab,
                  children: {
                    false: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpace.sm,
                      ),
                      child: Text(l.defectsOpenTab),
                    ),
                    true: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpace.sm,
                      ),
                      child: Text(l.defectsFixedTab),
                    ),
                  },
                  onValueChanged: (v) => setState(() => _fixedTab = v ?? false),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                child: Text(
                  _fixedTab
                      ? l.defectFixedCount(total)
                      : l.defectOpenCount(total),
                  style: TextStyle(
                    fontSize: AppFont.bodyLarge,
                    fontWeight: FontWeight.w700,
                    color: tone,
                  ),
                ),
              ),
              if (rows.isEmpty)
                Column(
                  children: [
                    const EmptyState(),
                    Text(
                      _fixedTab ? l.defectsFixedNone : l.defectsNone,
                      style: TextStyle(color: context.appPalette.muted),
                    ),
                  ],
                ),
              for (final e in rows)
                AppCard(
                  onTap: _fixedTab || e.pending ? null : () => _fix(e),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpace.lg,
                    vertical: AppSpace.lg,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              catalog == null
                                  ? ''
                                  : productLabel(
                                      context,
                                      catalog,
                                      modelId: e.modelId,
                                      typeId: e.typeId,
                                      part: e.note,
                                      colorId: e.colorId,
                                      sizeId: e.sizeId,
                                    ),
                              style: const TextStyle(
                                fontSize: AppFont.body,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: AppSpace.xs),
                            Text(
                              context.tr(
                                departments[e.departmentId]?.fullName ?? '',
                              ),
                              style: sub,
                            ),
                            const SizedBox(height: AppSpace.xxs),
                            Text(
                              dayHeading(
                                context,
                                _fixedTab ? (e.repairedOn ?? e.date) : e.date,
                              ),
                              style: sub,
                            ),
                            if (_fixedTab) ...[
                              const SizedBox(height: AppSpace.xxs),
                              Text(
                                l.fixedNoPayNote,
                                style: TextStyle(
                                  color: context.appPalette.muted,
                                  fontSize: AppFont.caption,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${qty(e)}',
                            style: TextStyle(
                              fontSize: AppFont.headline,
                              fontWeight: FontWeight.w800,
                              color: tone,
                            ),
                          ),
                          if (!_fixedTab)
                            Text(
                              l.markFixed,
                              style: const TextStyle(
                                color: AppColors.blue,
                                fontSize: AppFont.caption,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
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
