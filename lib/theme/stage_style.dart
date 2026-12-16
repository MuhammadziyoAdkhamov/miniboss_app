import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../core/domain/stage.dart';
import 'app_colors.dart';
import 'tokens.dart';

/// Har bosqichning yagona rangi va ikonkasi — ilovaning hamma joyida bir xil:
/// bosh ekran, partiya progressi, partiya sahifasi, oynalar, hodim
/// lavozimi, oylik tafsiloti, statistika.
extension StageStyle on Stage {
  Color get color => switch (this) {
    Stage.bichuv => AppColors.orange,
    Stage.overlok => AppColors.slate,
    Stage.tikuv => AppColors.blue,
    Stage.raspa => AppColors.pink,
    Stage.chistka => AppColors.purple,
    Stage.piston => AppColors.brown,
    Stage.dazmol => AppColors.teal,
    Stage.upakovka => AppColors.green,
  };

  IconData get icon => switch (this) {
    Stage.bichuv => CupertinoIcons.scissors,
    Stage.overlok => Icons.linear_scale_rounded,
    Stage.tikuv => Icons.checkroom,
    Stage.raspa => Icons.design_services_rounded,
    Stage.chistka => Icons.cleaning_services_rounded,
    Stage.piston => Icons.push_pin_rounded,
    Stage.dazmol => Icons.iron_rounded,
    Stage.upakovka => CupertinoIcons.cube_box_fill,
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

/// Rangli bosqich plitkasi (bosh ekran): nom, katta raqam, ikki izoh.
class StageTile extends StatelessWidget {
  const StageTile({
    super.key,
    required this.stage,
    required this.value,
    this.caption,
    this.today,
    this.onTap,
    this.enabled = true,
  });

  final Stage stage;
  final String value;
  final String? caption;
  final String? today;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Material(
    color: enabled ? stage.color : kSkippedStageColor,
    borderRadius: BorderRadius.circular(AppRadius.xl),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      highlightColor: Colors.black.withValues(alpha: 0.12),
      child: SizedBox(
        height: kMinTap * 3.5,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.md),
          child: LayoutBuilder(
            builder: (context, c) => FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: c.maxWidth,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Icon(stage.icon, size: AppIcon.md, color: Colors.white),
                        const SizedBox(width: AppSpace.sm),
                        Expanded(
                          child: _white(
                            stage.title,
                            AppFont.bodyLarge,
                            FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpace.xs),
                    _white(value, AppFont.headlineLarge, FontWeight.w800),
                    if (caption != null)
                      _white(caption!, AppFont.body, FontWeight.w500),
                    if (today != null)
                      _white(today!, AppFont.body, FontWeight.w700),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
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
