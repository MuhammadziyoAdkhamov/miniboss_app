import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/ui.dart';

/// Davr almashtirgich: ‹ oldingi davr | davr nomi | keyingi davr ›.
/// Strelka bosilmaydigan bo'lsa (birinchi/oxirgi davr) — xira.
class PeriodNav extends StatelessWidget {
  const PeriodNav({super.key, required this.label, this.onOlder, this.onNewer});

  final String label;

  /// Oldingi (eskiroq) davrga o'tish; null — eskirog'i yo'q.
  final VoidCallback? onOlder;

  /// Keyingi (yangiroq) davrga o'tish; null — yangirog'i yo'q.
  final VoidCallback? onNewer;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final l = context.l10n;
    Widget arrow(IconData icon, String tooltip, VoidCallback? onTap) =>
        IconButton(
          tooltip: tooltip,
          onPressed: onTap,
          constraints: const BoxConstraints(
            minWidth: kMinTap,
            minHeight: kMinTap,
          ),
          iconSize: AppIcon.lg,
          color: p.accent,
          disabledColor: p.chevron,
          icon: Icon(icon),
        );
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.xs,
          vertical: AppSpace.xs,
        ),
        child: Row(
          children: [
            arrow(CupertinoIcons.chevron_left, l.previousPeriod, onOlder),
            Expanded(
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFont.title,
                  fontWeight: FontWeight.w700,
                  color: p.text,
                ),
              ),
            ),
            arrow(CupertinoIcons.chevron_right, l.nextPeriod, onNewer),
          ],
        ),
      ),
    );
  }
}
