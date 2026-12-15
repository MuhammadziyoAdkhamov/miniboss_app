import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart'
    show Divider, IconButton, InkWell, Material, Tooltip;
import 'package:flutter/services.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/kit.dart';

/// Ish holati rangi hamma joyda bir xil: jarayonda — to'q sariq,
/// qabul qilindi — yashil.
Color workStateColor(BuildContext context, {required bool inProgress}) =>
    inProgress ? AppColors.orange : context.appPalette.success;

/// Holat yorlig'i (rangli fon, ikonka va matn).
class WorkStatePill extends StatelessWidget {
  const WorkStatePill({
    super.key,
    required this.text,
    required this.inProgress,
  });
  final String text;
  final bool inProgress;

  @override
  Widget build(BuildContext context) => Pill(
    text,
    color: workStateColor(context, inProgress: inProgress),
    icon: inProgress ? CupertinoIcons.gear : CupertinoIcons.checkmark,
  );
}

/// Ishchi qatori: avatar, nom (to'liq kenglikda), ostida izoh yoki holat
/// yorliqlari, o'ngda katta son. Bo'lim va ish yozish ro'yxatlarida bir xil.
class WorkerLine extends StatelessWidget {
  const WorkerLine({
    super.key,
    required this.name,
    this.subtitle,
    this.below = const [],
    this.value,
    this.onTap,
  });
  final String name;
  final String? subtitle;

  /// Nom ostidagi yorliqlar (holat, "Yuborilmagan").
  final List<Widget> below;

  /// O'ngdagi katta son (masalan, "44 ta").
  final String? value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTap + AppSpace.lg),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.md,
            AppSpace.md,
          ),
          // Son qator kengligining ko'pi bilan 40% ini oladi: katta son va
          // katta shriftda kichrayadi, nom ustuvor qoladi.
          child: LayoutBuilder(
            builder: (context, box) => Row(
              children: [
                Avatar(name: name),
                const SizedBox(width: AppSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: AppFont.title,
                          fontWeight: FontWeight.w500,
                          color: p.text,
                        ),
                      ),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpace.xxs),
                          child: Text(
                            subtitle!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFont.label,
                              color: p.muted,
                            ),
                          ),
                        ),
                      if (below.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpace.xs),
                          child: Wrap(
                            spacing: AppSpace.sm,
                            runSpacing: AppSpace.xs,
                            children: below,
                          ),
                        ),
                    ],
                  ),
                ),
                if (value != null) ...[
                  const SizedBox(width: AppSpace.md),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * 0.4),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        value!,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: AppFont.titleLarge,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ],
                if (onTap != null)
                  Padding(
                    padding: const EdgeInsets.only(left: AppSpace.sm),
                    child: Icon(
                      CupertinoIcons.chevron_forward,
                      size: AppIcon.sm,
                      color: p.chevron,
                    ),
                  )
                else
                  const SizedBox(width: AppSpace.xs),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kun sarlavhasi: chapda kun, o'ngda jami (katta, toshmaydi).
class DayHeader extends StatelessWidget {
  const DayHeader({super.key, required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
    child: LayoutBuilder(
      builder: (context, box) => Row(
        children: [
          Expanded(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: AppFont.title,
                fontWeight: FontWeight.w700,
                color: context.appPalette.text,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: box.maxWidth * 0.4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  fontSize: AppFont.titleLarge,
                  fontWeight: FontWeight.w800,
                  color: context.appPalette.text,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Ishchining bitta ish kartasi. Tartib: model → qismlar → rang va son →
/// holat. Bosish — holat/o'chirish, uzun bosish — modelni tahrirlash,
/// qalam — sonini o'zgartirish, "+" ([onAdd]) — shu modelga yana ish.
class JobCard extends StatelessWidget {
  const JobCard({
    super.key,
    required this.model,
    required this.parts,
    required this.details,
    required this.quantity,
    required this.state,
    required this.inProgress,
    required this.editQtyTooltip,
    required this.onTap,
    required this.onLongPress,
    required this.onEditQty,
    this.color,
    this.onAdd,
    this.addTooltip,
  });

  /// "MODEL: ..." sarlavhasi.
  final String model;
  final String parts;

  /// Rang · izoh · sana.
  final String details;
  final String quantity;

  /// Holat matni (navbatda bo'lsa, shu belgi bilan).
  final String state;
  final bool inProgress;
  final String editQtyTooltip;

  /// Rang namunasi (katalogda rang qiymati bo'lsa).
  final Color? color;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final VoidCallback onEditQty;

  /// Shu modelga qism, rang va son qo'shish (null — "+" ko'rinmaydi).
  final VoidCallback? onAdd;
  final String? addTooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    return Material(
      color: p.surface,
      borderRadius: BorderRadius.circular(AppRadius.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: () {
          HapticFeedback.mediumImpact();
          onLongPress();
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.xs,
            AppSpace.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Model va qismlar.
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppSpace.xs),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            model,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: AppFont.title,
                              fontWeight: FontWeight.w700,
                              color: p.text,
                            ),
                          ),
                          if (parts.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(
                                top: AppSpace.xxs,
                              ),
                              child: Text(
                                parts,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: AppFont.label,
                                  color: p.muted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: editQtyTooltip,
                    onPressed: onEditQty,
                    icon: Icon(
                      CupertinoIcons.pencil,
                      size: AppIcon.md,
                      color: p.muted,
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.only(right: AppSpace.md),
                child: Divider(height: AppSpace.xl),
              ),
              // 2. Rang va son (son katta, tor joyda kichrayadi).
              Padding(
                padding: const EdgeInsets.only(right: AppSpace.md),
                child: LayoutBuilder(
                  builder: (context, box) => Row(
                    children: [
                      if (color != null) ...[
                        Container(
                          width: AppIcon.sm,
                          height: AppIcon.sm,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                            border: Border.all(color: p.outline),
                          ),
                        ),
                        const SizedBox(width: AppSpace.sm),
                      ],
                      Expanded(
                        child: Text(
                          details,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: AppFont.label,
                            color: p.text,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpace.md),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: box.maxWidth * 0.5,
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerRight,
                          child: Text(
                            quantity,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: AppFont.headline,
                              fontWeight: FontWeight.w800,
                              color: p.text,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpace.md),
              // 3. Holat; o'ngda "+" (shu modelga yana ish).
              Padding(
                padding: const EdgeInsets.only(right: AppSpace.md),
                child: Row(
                  children: [
                    Flexible(
                      child: WorkStatePill(text: state, inProgress: inProgress),
                    ),
                    if (onAdd != null) ...[
                      const Spacer(),
                      _AddButton(tooltip: addTooltip, onTap: onAdd!),
                    ],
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

/// Kartadagi "+": och ko'k kvadrat, bosiladigan joy 48×48.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.onTap, this.tooltip});
  final VoidCallback onTap;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final button = Material(
      color: p.accent.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: SizedBox(
          width: kMinTap,
          height: kMinTap,
          child: Icon(CupertinoIcons.add, size: AppIcon.lg, color: p.accent),
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}
