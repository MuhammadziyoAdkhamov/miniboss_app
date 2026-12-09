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
    final departments = {
      for (final d in ref.watch(departmentsProvider).value ?? const <Department>[])
        d.id: d,
    };
    return AppShell(
      title: l.defectsTitle,
      activePath: Routes.defects,
      child: AsyncValueView(
        value: ref.watch(defectEntriesProvider),
        onRetry: () => ref.invalidate(defectEntriesProvider),
        builder: (all) {
          final open = all.where((e) => e.defects > 0).toList();
          final fixed = all.where((e) => e.repaired > 0).toList();
          final openCount = open.fold<int>(0, (s, e) => s + e.defects);
          final fixedCount = fixed.fold<int>(0, (s, e) => s + e.repaired);
          final rows = _fixedTab ? fixed : open;
          return PageList(
            onRefresh: () => ref.invalidate(defectEntriesProvider),
            children: [
              SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<bool>(
                  groupValue: _fixedTab,
                  children: {
                    false: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(l.defectsOpenTab),
                    ),
                    true: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text(l.defectsFixedTab),
                    ),
                  },
                  onValueChanged: (v) => setState(() => _fixedTab = v ?? false),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  _fixedTab
                      ? l.defectFixedCount(fixedCount)
                      : l.defectOpenCount(openCount),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _fixedTab ? AppColors.green : AppColors.red,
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
                GoldCard(
                  onTap: _fixedTab || e.pending ? null : () => _fix(e),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              context.tr(
                                departments[e.departmentId]?.fullName ?? '',
                              ),
                              style: TextStyle(
                                color: context.appPalette.muted,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dayHeading(
                                context,
                                _fixedTab ? (e.repairedOn ?? e.date) : e.date,
                              ),
                              style: TextStyle(
                                color: context.appPalette.muted,
                                fontSize: 15,
                              ),
                            ),
                            if (_fixedTab) ...[
                              const SizedBox(height: 2),
                              Text(
                                l.fixedNoPayNote,
                                style: TextStyle(
                                  color: context.appPalette.muted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${_fixedTab ? e.repaired : e.defects}',
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: _fixedTab ? AppColors.green : AppColors.red,
                            ),
                          ),
                          if (!_fixedTab)
                            Text(
                              l.markFixed,
                              style: const TextStyle(
                                color: AppColors.blue,
                                fontSize: 14,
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
