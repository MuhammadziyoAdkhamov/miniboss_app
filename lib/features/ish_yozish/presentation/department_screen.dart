import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/data/catalog_repository.dart';
import '../../../core/router/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/adaptive_scaffold.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';
import '../data/work_repository.dart';

class DepartmentScreen extends ConsumerWidget {
  const DepartmentScreen({super.key, required this.id});
  final int id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final day = ref.watch(departmentDayProvider(id));
    final catalog = ref.watch(catalogProvider).value;
    return AppShell(
      title: day.hasValue
          ? context.tr(day.requireValue.department.displayName)
          : l.homeDepartments,
      activePath: Routes.work,
      child: AsyncValueView(
        value: day,
        onRetry: () => ref.invalidate(departmentDayProvider(id)),
        builder: (d) => PageList(
          spacing: 22,
          children: [
            GroupSection(
              children: [
                GroupRow(title: l.today, value: l.pcsShort(d.total)),
                GroupRow(
                  title: l.worker,
                  value: l.workersCount(d.workers.length),
                  valueColor: context.appPalette.text,
                ),
              ],
            ),
            if (d.workers.isEmpty)
              const EmptyState()
            else
              GroupSection(
                children: [
                  for (final w in d.workers)
                    GroupRow(
                      title: context.tr(w.worker.fio),
                      // Sonida navbatdagi (yuborilmagan) yozuv bor.
                      icon: w.last?.pending == true
                          ? CupertinoIcons.cloud_upload
                          : null,
                      iconColor: AppColors.orange,
                      subtitle: w.last?.pending == true
                          ? l.notSent
                          : w.last == null || catalog == null
                          ? null
                          : productLabel(
                              context,
                              catalog,
                              modelId: w.last!.modelId,
                              typeId: w.last!.typeId,
                              part: w.last!.note,
                              colorId: w.last!.colorId,
                              sizeId: w.last!.sizeId,
                            ),
                      value: l.pcsShort(w.quantity),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
