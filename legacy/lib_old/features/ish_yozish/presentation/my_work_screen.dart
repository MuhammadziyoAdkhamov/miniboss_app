import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../sync/presentation/not_sent_mark.dart';
import '../data/work_repository.dart';
import '../domain/work_models.dart';
import 'model_work_card.dart';
import 'work_day_parts.dart';
import '../../../core/theme/tokens.dart';

class MyWorkScreen extends ConsumerWidget {
  const MyWorkScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final state = ref.watch(authProvider);
    if (state is! AuthLoggedIn) return const SizedBox.shrink();
    final work = ref.watch(myWorkProvider(state.user.id));
    final catalogValue = ref.watch(catalogProvider);

    return AppShell(
      title: l.myWork,
      activePath: Routes.myWork,
      // Katalog (model nomlari, rang) kelmaguncha "ma'lumot yo'q" emas —
      // yuklanish yoki xato (qayta urinish bilan) ko'rinadi.
      child: AsyncValueView(
        value: catalogValue,
        onRetry: () => ref.invalidate(catalogProvider),
        builder: (catalog) => AsyncValueView(
          value: work,
          onRetry: () => ref.invalidate(myWorkProvider(state.user.id)),
          builder: (list) {
            final byDay = <DateTime, List<WorkEntry>>{};
            for (final e in list) {
              byDay.putIfAbsent(e.date, () => []).add(e);
            }
            final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
            return PageList(
              onRefresh: () => ref.invalidate(myWorkProvider(state.user.id)),
              children: [
                if (days.isEmpty) const EmptyState(),
                for (final d in days) ...[
                  // Kun sarlavhasi ish yozish ro'yxatidagi kabi: kun va
                  // katta jami (tor ekranda toshmaydi).
                  DayHeader(
                    title: dayHeading(context, d),
                    value: l.pcs(setCount(byDay[d]!)),
                  ),
                  if (byDay[d]!.any((e) => e.pending))
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpace.xs,
                      ),
                      child: Row(
                        children: [
                          const Flexible(child: NotSentMark()),
                          const Spacer(),
                          Text(
                            l.pcsShort(
                              setCount(byDay[d]!.where((e) => e.pending)),
                            ),
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: AppFont.label,
                              fontWeight: FontWeight.w600,
                              color: AppColors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  for (final w in groupByModel(
                    byDay[d]!,
                    catalog.rate,
                    merge: true,
                  ))
                    ModelWorkCard(work: w, catalog: catalog),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
