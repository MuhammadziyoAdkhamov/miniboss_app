import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_text.dart';
import '../../../core/utils/format.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/excel_button.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ombor/data/fabric_repository.dart';
import '../../sotuv/data/sale_repository.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DefaultTabController(
      length: 3,
      child: AppShell(
        title: l.reports,
        activePath: Routes.reports,
        child: Column(
          children: [
            TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: l.productionReport),
                Tab(text: l.salesReport),
                Tab(text: l.fabricReport),
              ],
            ),
            const Expanded(
              child: TabBarView(
                children: [_ProductionTab(), _SalesTab(), _FabricTab()],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _row(BuildContext context, String label, String value) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 8),
  child: Row(
    children: [
      Expanded(child: Text(label, style: const TextStyle(fontSize: 16))),
      Text(
        value,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: context.appPalette.text,
          fontSize: 16,
        ),
      ),
    ],
  ),
);

class _ProductionTab extends ConsumerWidget {
  const _ProductionTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return AsyncValueView(
      value: ref.watch(allDepartmentDaysProvider),
      onRetry: () => ref.invalidate(allDepartmentDaysProvider),
      builder: (days) => PageList(
        children: [
          SectionCard(
            title: l.totalPieces,
            child: Text(
              l.pcs(days.fold<int>(0, (a, d) => a + d.total)),
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: context.appPalette.text,
              ),
            ),
          ),
          SectionCard(
            title: l.homeDepartments,
            child: Column(
              children: [
                for (final d in days)
                  _row(
                    context,
                    context.tr(d.department.displayName),
                    l.pcs(d.total),
                  ),
              ],
            ),
          ),
          const ExcelButton(
            path: '/hisobotlar/ishlab-chiqarish/excel',
            fileName: 'ishlab_chiqarish.xlsx',
          ),
        ],
      ),
    );
  }
}

class _SalesTab extends ConsumerWidget {
  const _SalesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return AsyncValueView(
      value: ref.watch(salesProvider),
      onRetry: () => ref.invalidate(salesProvider),
      builder: (sales) {
        final byDay = <DateTime, int>{};
        for (final s in sales) {
          byDay[s.date] = (byDay[s.date] ?? 0) + s.quantity;
        }
        final days = byDay.keys.toList()..sort((a, b) => b.compareTo(a));
        return PageList(
          children: [
            SectionCard(
              title: l.totalPieces,
              child: Text(
                l.pcs(byDay.values.fold<int>(0, (a, v) => a + v)),
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                  color: context.appPalette.text,
                ),
              ),
            ),
            SectionCard(
              title: l.byDays,
              child: days.isEmpty
                  ? const EmptyState()
                  : Column(
                      children: [
                        for (final d in days)
                          _row(
                            context,
                            dayHeading(context, d),
                            l.pcs(byDay[d]!),
                          ),
                      ],
                    ),
            ),
            const ExcelButton(
              path: '/hisobotlar/sotuv/excel',
              fileName: 'sotuv.xlsx',
            ),
          ],
        );
      },
    );
  }
}

class _FabricTab extends ConsumerWidget {
  const _FabricTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncValueView(
    value: ref.watch(fabricsProvider),
    onRetry: () => ref.invalidate(fabricsProvider),
    builder: (list) => PageList(
      children: [
        SectionCard(
          title: context.l10n.fabricStock,
          child: Column(
            children: [
              for (final f in list)
                _row(
                  context,
                  context.tr(f.name),
                  '${fmtNum(f.stock)} ${f.unit == 'kg' ? context.l10n.kg : context.l10n.meter}',
                ),
            ],
          ),
        ),
        const ExcelButton(
          path: '/hisobotlar/mato/excel',
          fileName: 'mato.xlsx',
        ),
      ],
    ),
  );
}
