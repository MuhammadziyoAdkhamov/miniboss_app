import 'package:flutter/cupertino.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/ui.dart';

/// Navbatdagi, serverga hali yetmagan yozuv belgisi.
class NotSentMark extends StatelessWidget {
  const NotSentMark({super.key});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(
        CupertinoIcons.cloud_upload,
        size: 16,
        color: AppColors.orange,
      ),
      const SizedBox(width: 4),
      Text(
        context.l10n.notSent,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.orange,
        ),
      ),
    ],
  );
}
