import 'package:flutter/cupertino.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui.dart';
import '../../../core/theme/tokens.dart';

/// Navbatdagi, serverga hali yetmagan yozuv belgisi: to'q sariq fonli
/// yorliq. Matn asosiy rangda — oq fonda ham aniq o'qiladi.
class NotSentMark extends StatelessWidget {
  const NotSentMark({super.key});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(
      horizontal: AppSpace.sm,
      vertical: AppSpace.xxs,
    ),
    decoration: BoxDecoration(
      color: AppColors.orange.withValues(alpha: 0.16),
      borderRadius: BorderRadius.circular(AppRadius.sm),
    ),
    // Tor joyda (kichik telefon, katta shrift) toshmaydi — kichrayadi;
    // cheksiz kenglikdagi Row ichida esa o'z o'lchamida turadi.
    child: FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            CupertinoIcons.cloud_upload,
            size: AppIcon.sm,
            color: AppColors.orange,
          ),
          const SizedBox(width: AppSpace.xs),
          Text(
            context.l10n.notSent,
            maxLines: 1,
            style: TextStyle(
              fontSize: AppFont.label,
              fontWeight: FontWeight.w600,
              color: context.appPalette.text,
            ),
          ),
        ],
      ),
    ),
  );
}
