import 'package:flutter/material.dart';

import '../../../core/widgets/kit.dart';
import '../../../core/widgets/ui.dart';

/// Davr almashtirgich: ‹ oldingi davr | davr nomi | keyingi davr ›.
/// Umumiy [PrevNextBar] ustida, strelkalarga davr yozuvlari bilan.
class PeriodNav extends StatelessWidget {
  const PeriodNav({super.key, required this.label, this.onOlder, this.onNewer});

  final String label;

  /// Oldingi (eskiroq) davrga o'tish; null — eskirog'i yo'q.
  final VoidCallback? onOlder;

  /// Keyingi (yangiroq) davrga o'tish; null — yangirog'i yo'q.
  final VoidCallback? onNewer;

  @override
  Widget build(BuildContext context) => PrevNextBar(
    label: label,
    onPrev: onOlder,
    onNext: onNewer,
    prevTooltip: context.l10n.previousPeriod,
    nextTooltip: context.l10n.nextPeriod,
  );
}
