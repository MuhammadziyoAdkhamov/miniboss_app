import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/domain/stage.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/async_body.dart';
import '../../../theme/stage_style.dart';
import '../data/production_repository.dart';
import '../domain/production.dart';

/// Bo'limlar kafeli: har bo'limda ishdagi, kutayotgan va bugun bajarilgan
/// dona. Bosilsa bo'lim ekrani ochiladi.
class StageTilesGrid extends ConsumerWidget {
  const StageTilesGrid({super.key, this.footer = const []});

  /// Kafellar ostidagi qo'shimcha bloklar.
  final List<Widget> footer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(stageSummariesProvider);
    Future<void> refresh() async {
      refreshProduction(ref);
      await ref.read(stageSummariesProvider.future);
    }

    return RefreshIndicator(
      onRefresh: refresh,
      child: AsyncBody<List<StageSummary>>(
        value: value,
        onRetry: refresh,
        data: (list) => LayoutBuilder(
          builder: (context, c) {
            final cols = c.maxWidth >= 900 ? 4 : (c.maxWidth >= 600 ? 3 : 2);
            const gap = 12.0;
            final w = (c.maxWidth - 32 - (cols - 1) * gap) / cols;
            final byStage = {for (final s in list) s.stage: s};
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 112),
              children: [
                Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    for (final st in Stage.values)
                      SizedBox(
                        width: w,
                        child: _tile(context, st, byStage[st]),
                      ),
                  ],
                ),
                ...footer,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tile(BuildContext context, Stage st, StageSummary? s) {
    final busy = (s?.given ?? 0) + (s?.inProcess ?? 0);
    return StageTile(
      stage: st,
      value: groupDigits(busy),
      // Bichuvda dona emas, ochiq bichuvlar soni.
      unit: st == Stage.bichuv ? 'bichuv' : 'ishda',
      lines: [
        if (st == Stage.bichuv)
          ('Boshlanmagan', groupDigits(s?.given ?? 0))
        else
          ('Kutmoqda', groupDigits(s?.waiting ?? 0)),
        ('Bugun tayyor', groupDigits(s?.doneToday ?? 0)),
      ],
      onTap: () => context.push('/batches/stage/${st.api}'),
    );
  }
}
