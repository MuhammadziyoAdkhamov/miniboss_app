import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/kit.dart';
import '../../../../core/widgets/ui.dart';
import '../../../ish_yozish/data/work_repository.dart';
import 'home_rows.dart';

/// Tikuvchi: tepada bugun tikkani (katta raqam), pastda ishim va oyligim.
class TailorSection extends ConsumerWidget {
  const TailorSection({super.key, required this.workerId});
  final int workerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final p = context.appPalette;
    final today = tashkentToday();
    final mine = ref.watch(myWorkProvider(workerId)).value ?? const [];
    final total = mine
        .where((e) => e.date == today)
        .fold<int>(0, (a, e) => a + e.quantity);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: kHomeGap,
      children: [
        SectionCard(
          title: l.today,
          trailing: const IconBadge(
            icon: CupertinoIcons.scissors,
            color: AppColors.orange,
            size: kMinTap - AppSpace.sm,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              l.pcs(total),
              maxLines: 1,
              style: TextStyle(
                fontSize: AppFont.hero,
                fontWeight: FontWeight.w800,
                color: p.text,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
        GroupSection(
          children: [
            GroupRow(
              icon: CupertinoIcons.list_bullet,
              iconColor: AppColors.orange,
              title: l.myWork,
              onTap: () => context.go(Routes.myWork),
            ),
            GroupRow(
              icon: CupertinoIcons.creditcard_fill,
              iconColor: AppColors.green,
              title: l.mySalary,
              onTap: () => context.go(Routes.mySalary),
            ),
          ],
        ),
      ],
    );
  }
}
