import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../core/domain/stage.dart';
import 'app_colors.dart';
import 'tokens.dart';

/// Har bosqichning yagona rangi va ikonkasi — ilovaning hamma joyida bir xil:
/// bosh ekran, partiya progressi, partiya sahifasi, oynalar, hodim
/// lavozimi, oylik tafsiloti, statistika.
extension StageStyle on Stage {
  Color get color => switch (api) {
    'bichuv' => AppColors.orange,
    'overlok' => AppColors.slate,
    'tikuv' => AppColors.blue,
    'raspa' => AppColors.pink,
    'chizka' => AppColors.red,
    'chistka' => AppColors.purple,
    'piston' => AppColors.brown,
    'dazmol' => AppColors.teal,
    'upakovka' => AppColors.green,
    _ => AppColors.slate,
  };

  IconData get icon => switch (api) {
    'bichuv' => CupertinoIcons.scissors,
    'overlok' => Icons.linear_scale_rounded,
    'tikuv' => Icons.checkroom,
    'raspa' => Icons.design_services_rounded,
    'chizka' => Icons.gesture_rounded,
    'chistka' => Icons.cleaning_services_rounded,
    'piston' => Icons.push_pin_rounded,
    'dazmol' => Icons.iron_rounded,
    'upakovka' => CupertinoIcons.cube_box_fill,
    _ => Icons.build_rounded,
  };
}

/// O'chirilgan (o'tkazib yuboriladigan) bosqich rangi.
const Color kSkippedStageColor = AppColors.gray;

/// Bosqich belgisi: rangli doira ichida ikonka.
class StageBadge extends StatelessWidget {
  const StageBadge(
    this.stage, {
    super.key,
    this.size = 36,
    this.enabled = true,
  });

  final Stage stage;
  final double size;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: enabled ? stage.color : kSkippedStageColor,
      borderRadius: BorderRadius.circular(size * 0.3),
    ),
    alignment: Alignment.center,
    child: Icon(stage.icon, color: Colors.white, size: size * 0.55),
  );
}

/// Bosqich chipi (lavozim filtri, hodim belgisi).
class StageChip extends StatelessWidget {
  const StageChip(this.stage, {super.key, this.label});

  final Stage stage;
  final String? label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: stage.color.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(AppRadius.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(stage.icon, size: 16, color: stage.color),
        const SizedBox(width: 4),
        Text(
          label ?? stage.position,
          style: TextStyle(
            color: stage.color,
            fontWeight: FontWeight.w600,
            fontSize: AppFont.caption,
          ),
        ),
      ],
    ),
  );
}

/// Rangli bosqich plitkasi: nom, katta raqam va pastda "yorliq — son"
/// qatorlari. Rang biroz to'q: oq yozuv yashil va sariqda ham o'qiladi.
class StageTile extends StatelessWidget {
  const StageTile({
    super.key,
    required this.stage,
    required this.value,
    this.unit,
    this.lines = const [],
    this.onTap,
    this.enabled = true,
  });

  final Stage stage;
  final String value;

  /// Katta raqam nimani bildirishi ("dona ishda").
  final String? unit;

  /// Pastki qatorlar: (yorliq, son).
  final List<(String, String)> lines;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final base = enabled ? stage.color : kSkippedStageColor;
    return Material(
      color: Color.lerp(base, Colors.black, 0.16),
      borderRadius: BorderRadius.circular(AppRadius.xl),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        highlightColor: Colors.black.withValues(alpha: 0.12),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Icon(stage.icon, size: AppIcon.lg, color: Colors.white),
                  const SizedBox(width: AppSpace.sm),
                  Expanded(
                    child: _white(stage.title, AppFont.title, FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: AppSpace.xs),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: _white(value, AppFont.display, FontWeight.w800),
                  ),
                  if (unit != null) ...[
                    const SizedBox(width: AppSpace.sm),
                    _white(unit!, AppFont.label, FontWeight.w600),
                  ],
                ],
              ),
              for (final (label, n) in lines)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpace.xxs),
                  child: Row(
                    children: [
                      Expanded(
                        child: _white(label, AppFont.label, FontWeight.w500),
                      ),
                      const SizedBox(width: AppSpace.sm),
                      _white(n, AppFont.bodyLarge, FontWeight.w800),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

Widget _white(String text, double size, FontWeight weight) => FittedBox(
  fit: BoxFit.scaleDown,
  alignment: Alignment.centerLeft,
  child: Text(
    text,
    maxLines: 1,
    style: TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: Colors.white,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  ),
);

/// Ism bosh harflari bilan doira (iOS uslubi).
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.radius = 20});

  final String name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    final text = parts
        .take(2)
        .map((e) => e.characters.first)
        .join()
        .toUpperCase();
    return Container(
      width: radius * 2,
      height: radius * 2,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [AppColors.avatarTop, AppColors.avatarBottom],
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: radius * 0.78,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}
