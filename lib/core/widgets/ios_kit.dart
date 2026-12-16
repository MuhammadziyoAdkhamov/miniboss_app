// iOS uslubidagi umumiy widgetlar (eski 1.0.12 versiyadan ko'chirilgan).
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_colors.dart';
import '../../theme/tokens.dart';

bool isWide(BuildContext c) => MediaQuery.sizeOf(c).width >= 720;

final _digitGap = RegExp(r'(?<=\d) (?=\d)');
final _unitGap = RegExp(r"(?<=\d) (?=(so'm|dona|kg|ta|mln)\b)");

/// Son va birligi qator oxirida bo'linmasin: "51 650 / 000 so'm" emas,
/// butunicha keyingi qatorga o'tadi.
String unbroken(String s) => s
    .replaceAll(_digitGap, '\u00A0')
    .replaceAll(_unitGap, '\u00A0')
    .replaceAll('-filial', '\u2011filial');

/// Yorliq chapda, qiymat o'ngda: summa va dona qatorlari uchun yagona
/// ko'rinish. Sig'masa qiymat kichrayadi, yorliq so'z bo'yicha ko'chadi.
class ValueLine extends StatelessWidget {
  const ValueLine(
    this.label,
    this.value, {
    super.key,
    this.color,
    this.strong = false,
    this.onTap,
  });

  final String label;
  final String value;
  final Color? color;

  /// Natija qatori: katta va qalin.
  final bool strong;

  /// Berilsa qiymat bosiladi (ko'k va strelka bilan).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final row = LayoutBuilder(
      builder: (context, c) => Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: strong ? AppFont.bodyLarge : AppFont.body,
                fontWeight: strong ? FontWeight.w700 : FontWeight.w400,
                color: strong ? p.text : p.muted,
              ),
            ),
          ),
          const SizedBox(width: AppSpace.md),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: c.maxWidth * 0.62),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                maxLines: 1,
                style: TextStyle(
                  fontSize: strong ? AppFont.titleLarge : AppFont.bodyLarge,
                  fontWeight: strong ? FontWeight.w800 : FontWeight.w600,
                  color: color ?? (onTap == null ? p.text : p.accent),
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ),
          if (onTap != null)
            Icon(
              CupertinoIcons.chevron_forward,
              size: AppIcon.sm,
              color: p.accent,
            ),
        ],
      ),
    );
    if (onTap == null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.xs),
        child: row,
      );
    }
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: kMinTap),
        child: Align(child: row),
      ),
    );
  }
}

/// Bitta yozuv (sotuv, xomashyo, zaxira): nom, izoh va ostida yorliqli
/// qiymatlar.
class RecordTile extends StatelessWidget {
  const RecordTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.badge,
    this.lines = const [],
    this.onTap,
    this.onLongPress,
    this.muted = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;

  /// Holat belgisi (masalan, "Bekor qilingan").
  final Widget? badge;
  final List<Widget> lines;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// Kuchini yo'qotgan yozuv: nom ham kulrang.
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final badge = this.badge;
    final leading = this.leading;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress == null
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onLongPress!();
            },
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (leading != null) ...[
                  leading,
                  const SizedBox(width: AppSpace.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        unbroken(title),
                        style: TextStyle(
                          fontSize: AppFont.title,
                          fontWeight: FontWeight.w600,
                          color: muted ? p.muted : p.text,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          unbroken(subtitle!),
                          style: TextStyle(
                            fontSize: AppFont.label,
                            color: p.muted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            if (badge != null)
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.sm),
                child: Align(alignment: Alignment.centerLeft, child: badge),
              ),
            if (lines.isNotEmpty) const SizedBox(height: AppSpace.sm),
            ...lines,
          ],
        ),
      ),
    );
  }
}

enum AppButtonKind { primary, secondary, text, danger }

/// Yagona tugma: asosiy (to'q), ikkilamchi (oq), matnli va qizil (o'chirish).
/// `busy` paytida aylana ko'rsatadi va bosilmaydi. Balandligi 54 (≥48).
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.busy = false,
    this.kind = AppButtonKind.primary,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final AppButtonKind kind;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final enabled = onPressed != null && !busy;
    final (bg, fg) = switch (kind) {
      AppButtonKind.primary => (p.accent, p.onAccent),
      AppButtonKind.secondary => (p.surface, p.accent),
      AppButtonKind.text => (Colors.transparent, p.accent),
      AppButtonKind.danger => (p.danger, p.onAccent),
    };
    final filled =
        kind == AppButtonKind.primary || kind == AppButtonKind.danger;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: enabled || !filled ? bg : bg.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          highlightColor: (filled ? Colors.black : p.fill).withValues(
            alpha: filled ? 0.12 : 1,
          ),
          onTap: enabled
              ? () {
                  HapticFeedback.selectionClick();
                  onPressed!();
                }
              : null,
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
            child: busy
                ? CupertinoActivityIndicator(color: fg)
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          color: enabled || filled ? fg : p.muted,
                          size: AppIcon.md,
                        ),
                        const SizedBox(width: AppSpace.sm),
                      ],
                      Flexible(
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: enabled || filled ? fg : p.muted,
                            fontWeight: FontWeight.w600,
                            fontSize: AppFont.bodyLarge,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Oq karta (bosiladigan).
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(AppSpace.lg),
    this.selected = false,
  });
  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsets padding;
  final bool selected;

  @override
  Widget build(BuildContext context) => Material(
    color: context.appPalette.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      side: selected
          ? BorderSide(color: context.appPalette.accent, width: 2)
          : BorderSide.none,
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      onLongPress: onLongPress == null
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onLongPress!();
            },
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// Mijoz katta, bir qarashda o'qiladigan yozuvni xohlaydi: telefonda hamma
/// shrift 15%, planshetda 30% kattaroq (tizim sozlamasi ham hisobga olinadi,
/// lekin haddan oshmaydi).
class AppTextScale extends StatelessWidget {
  const AppTextScale({super.key, required this.child, this.factor = 1});
  final Widget? child;

  /// Foydalanuvchi tanlagan yozuv o'lchami (Kichik 0.9 … Juda katta 1.25).
  final double factor;

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final tablet = mq.size.shortestSide >= 600;
    final scale = (mq.textScaler.scale(1) * (tablet ? 1.3 : 1.15) * factor)
        .clamp(0.95, 1.8);
    return MediaQuery(
      data: mq.copyWith(textScaler: TextScaler.linear(scale)),
      child: child ?? const SizedBox.shrink(),
    );
  }
}

class Choice<T> {
  const Choice(this.value, this.label, {this.dot});
  final T value;
  final String label;
  final Color? dot;
}

/// Tanlov tugmalari (iOS "capsule" ko'rinishi).
class ChoiceGroup<T> extends StatelessWidget {
  const ChoiceGroup({
    super.key,
    required this.choices,
    required this.value,
    required this.onChanged,
    this.onLongPress,
  });
  final List<Choice<T>> choices;
  final T? value;
  final ValueChanged<T> onChanged;

  /// Bosib turilganda (masalan, tahrirlash oynasi).
  final ValueChanged<T>? onLongPress;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final c in choices)
        _ChoiceTile(
          label: c.label,
          dot: c.dot,
          selected: c.value == value,
          onTap: () => onChanged(c.value),
          onLongPress: onLongPress == null
              ? null
              : () {
                  HapticFeedback.mediumImpact();
                  onLongPress!(c.value);
                },
        ),
    ],
  );
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.onLongPress,
    this.dot,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final Color? dot;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? context.appPalette.accent : context.appPalette.fill,
    borderRadius: BorderRadius.circular(AppRadius.round),
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadius.round),
      onTap: onTap,
      onLongPress: onLongPress,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.md,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (dot != null) ...[
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: dot,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected
                          ? Colors.white
                          : context.appPalette.outline,
                      width: 1.5,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpace.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: AppFont.bodyLarge,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected
                        ? context.appPalette.onAccent
                        : context.appPalette.text,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Oq karta: ixtiyoriy sarlavha bilan.
class SectionCard extends StatelessWidget {
  const SectionCard({
    super.key,
    this.title,
    this.trailing,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.lg),
  });
  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Material(
    color: context.appPalette.surface,
    borderRadius: BorderRadius.circular(AppRadius.md),
    child: Padding(
      padding: padding,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null || trailing != null)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpace.md),
                child: Row(
                  children: [
                    if (title != null)
                      Expanded(
                        child: Text(
                          title!,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: AppFont.title,
                            color: context.appPalette.text,
                          ),
                        ),
                      ),
                    ?trailing,
                  ],
                ),
              ),
            child,
          ],
        ),
      ),
    ),
  );
}

/// Kontaktlardagidek: kulrang doira, oq bosh harflar.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.radius = 22});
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

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color, this.icon});
  final String text;
  final Color? color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.appPalette.accent;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.md,
        vertical: AppSpace.sm,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AppSpace.sm),
          ],
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: context.inkOf(color),
                fontWeight: FontWeight.w600,
                fontSize: AppFont.label,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ProgressLine extends StatelessWidget {
  const ProgressLine({super.key, required this.percent, this.color});
  final double percent;
  final Color? color;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppRadius.sm),
    child: LinearProgressIndicator(
      value: (percent / 100).clamp(0, 1),
      minHeight: 10,
      backgroundColor: context.appPalette.fill,
      color: color ?? context.appPalette.accent,
    ),
  );
}

/// Dumaloq foiz halqasi: o'rtasida foiz yoki [label]. [percent] 0–100.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.percent,
    this.size = 64,
    this.stroke = 8,
    this.color,
    this.label,
  });
  final double percent;
  final double size;
  final double stroke;
  final Color? color;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    final clamped = (percent / 100).clamp(0.0, 1.0);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RingPainter(
          value: clamped,
          stroke: stroke,
          track: p.surface2,
          color: color ?? p.accent,
        ),
        child: Center(
          child: Text(
            label ?? '${percent.clamp(0, 100).round()}%',
            style: TextStyle(
              fontSize: size * 0.26,
              fontWeight: FontWeight.w800,
              color: p.text,
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.value,
    required this.stroke,
    required this.track,
    required this.color,
  });
  final double value;
  final double stroke;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect =
        Offset(stroke / 2, stroke / 2) &
        Size(size.width - stroke, size.height - stroke);
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 6.2831853, false, base..color = track);
    if (value > 0) {
      canvas.drawArc(
        rect,
        -1.5707963,
        6.2831853 * value,
        false,
        base..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.value != value || old.color != color || old.track != track;
}

/// Sahifa tanasi: iOS "prujina" skroll, bir xil chekka masofalar.
class PageList extends StatelessWidget {
  const PageList({
    super.key,
    required this.children,
    this.spacing = 14,
    this.withFab = false,
    this.onRefresh,
  });
  final List<Widget> children;
  final double spacing;
  final bool withFab;
  final VoidCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    final list = ListView.separated(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      // Pastki tizim tugmalari (Android/iPhone) oxirgi tugmani yopmasin.
      padding: EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.xs,
        AppSpace.lg,
        (withFab ? 100 : AppSpace.xxl) + MediaQuery.paddingOf(context).bottom,
      ),
      itemCount: children.length,
      separatorBuilder: (_, _) => SizedBox(height: spacing),
      itemBuilder: (_, i) => children[i],
    );
    final refresh = onRefresh;
    if (refresh == null) return list;
    return RefreshIndicator.adaptive(
      onRefresh: () async => refresh(),
      child: list,
    );
  }
}

/// iOS tasdiqlash oynasi.
Future<bool> confirmDialog(
  BuildContext context,
  String message, {
  String? confirmLabel,
}) async {
  final r = await showCupertinoDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => CupertinoAlertDialog(
      content: Text(message, style: const TextStyle(fontSize: AppFont.body)),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(AppL10n.of(ctx).commonCancel),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          isDestructiveAction: confirmLabel != null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel ?? AppL10n.of(ctx).commonYes),
        ),
      ],
    ),
  );
  return r == true;
}

Future<int?> askNumber(
  BuildContext context, {
  required String title,
  int initial = 1,
}) async {
  final r = await askText(
    context,
    title: title,
    initial: '$initial',
    keyboardType: TextInputType.number,
    digitsOnly: true,
  );
  return r == null ? null : int.tryParse(r.trim());
}

Future<String?> askText(
  BuildContext context, {
  required String title,
  String initial = '',
  String? label,
  TextInputType? keyboardType,
  bool digitsOnly = false,
}) => showCupertinoDialog<String>(
  context: context,
  barrierDismissible: true,
  builder: (_) => _TextDialog(
    title: title,
    initial: initial,
    label: label,
    keyboardType: keyboardType,
    digitsOnly: digitsOnly,
  ),
);

class _TextDialog extends StatefulWidget {
  const _TextDialog({
    required this.title,
    required this.initial,
    this.label,
    this.keyboardType,
    this.digitsOnly = false,
  });
  final String title;
  final String initial;
  final String? label;
  final TextInputType? keyboardType;
  final bool digitsOnly;

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _c = TextEditingController(text: widget.initial)
    ..selection = TextSelection(
      baseOffset: 0,
      extentOffset: widget.initial.length,
    );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _submit() => Navigator.pop(context, _c.text);

  @override
  Widget build(BuildContext context) => CupertinoAlertDialog(
    title: Text(
      widget.title,
      style: const TextStyle(fontSize: AppFont.bodyLarge),
    ),
    content: Padding(
      padding: const EdgeInsets.only(top: AppSpace.lg),
      child: Material(
        type: MaterialType.transparency,
        child: TextField(
          controller: _c,
          keyboardType: widget.keyboardType,
          inputFormatters: [
            if (widget.digitsOnly) FilteringTextInputFormatter.digitsOnly,
          ],
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _submit(),
          style: const TextStyle(fontSize: AppFont.bodyLarge),
          decoration: InputDecoration(
            hintText: widget.label,
            fillColor: context.appPalette.surface,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpace.md,
              vertical: AppSpace.md,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              borderSide: BorderSide(color: context.appPalette.outline),
            ),
          ),
        ),
      ),
    ),
    actions: [
      CupertinoDialogAction(
        onPressed: () => Navigator.pop(context),
        child: Text(AppL10n.of(context).commonCancel),
      ),
      CupertinoDialogAction(
        isDefaultAction: true,
        onPressed: _submit,
        child: Text(AppL10n.of(context).commonSave),
      ),
    ],
  );
}

/// Teng kenglikdagi plitkalar to'ri (telefon: 3 ustun, katta ekran: 4+).
class TileGrid extends StatelessWidget {
  const TileGrid({
    super.key,
    required this.children,
    this.phoneColumns = 3,
    this.gap = 10,
    this.fillLastRow = false,
  });
  final List<Widget> children;
  final int phoneColumns;
  final double gap;

  /// To'lmagan oxirgi qator kartalari butun enga cho'ziladi.
  final bool fillLastRow;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final cols = c.maxWidth >= 900
          ? 5
          : (c.maxWidth >= 600 ? 4 : phoneColumns);
      double widthFor(int n) => (c.maxWidth - gap * (n - 1)) / n;
      final rest = fillLastRow ? children.length % cols : 0;
      final full = children.length - rest;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (i, e) in children.indexed)
            SizedBox(
              // Yaxlitlash xatosi kartani keyingi qatorga tushirmasin.
              width: widthFor(i < full ? cols : rest) - 0.01,
              child: e,
            ),
        ],
      );
    },
  );
}

class AppTile extends StatelessWidget {
  const AppTile({
    super.key,
    required this.title,
    this.value,
    required this.icon,
    required this.onTap,
    this.highlight = false,
  });
  final String title;
  final String? value;
  final IconData icon;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    selected: highlight,
    padding: const EdgeInsets.all(AppSpace.lg),
    child: SizedBox(
      height: 92,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconBadge(icon: icon),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: AppFont.label,
                  color: context.appPalette.muted,
                ),
              ),
              if (value != null)
                Text(
                  value!,
                  style: TextStyle(
                    fontSize: AppFont.headline,
                    fontWeight: FontWeight.w700,
                    color: context.appPalette.text,
                  ),
                ),
            ],
          ),
        ],
      ),
    ),
  );
}

/// Almashtirgich paneli: ‹ oldingi | nom | keyingi › (davr, oy).
/// Strelka bosilmaydigan bo'lsa (null) — xira. Strelkalar ≥48.
class PrevNextBar extends StatelessWidget {
  const PrevNextBar({
    super.key,
    required this.label,
    this.onPrev,
    this.onNext,
    this.prevTooltip,
    this.nextTooltip,
  });

  final String label;

  /// Oldingi (eskiroq) bo'lakka o'tish; null — eskirog'i yo'q.
  final VoidCallback? onPrev;

  /// Keyingi (yangiroq) bo'lakka o'tish; null — yangirog'i yo'q.
  final VoidCallback? onNext;
  final String? prevTooltip;
  final String? nextTooltip;

  @override
  Widget build(BuildContext context) {
    final p = context.appPalette;
    Widget arrow(IconData icon, String? tooltip, VoidCallback? onTap) =>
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
        padding: const EdgeInsets.all(AppSpace.xs),
        child: Row(
          children: [
            arrow(CupertinoIcons.chevron_left, prevTooltip, onPrev),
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
            arrow(CupertinoIcons.chevron_right, nextTooltip, onNext),
          ],
        ),
      ),
    );
  }
}

/// Asosiy harakat tugmasi (masalan, "Иш ёзиш").
class BigAction extends StatelessWidget {
  const BigAction({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.onTap,
  });
  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.appPalette.accent,
    borderRadius: BorderRadius.circular(AppRadius.lg),
    child: InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      highlightColor: Colors.black.withValues(alpha: 0.12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpace.lg,
          vertical: AppSpace.lg,
        ),
        child: Row(
          children: [
            Icon(icon, size: 28, color: context.appPalette.onAccent),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: AppFont.title,
                      fontWeight: FontWeight.w600,
                      color: context.appPalette.onAccent,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: AppFont.label,
                        color: context.appPalette.onAccent.withValues(
                          alpha: 0.85,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Settings ilovasidagidek rangli kvadrat ichida oq ikonka.
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, required this.icon, this.color, this.size = 30});
  final IconData icon;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.appPalette.accent;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size * 0.24),
      ),
      child: Icon(icon, size: size * 0.64, color: Colors.white),
    );
  }
}

/// iOS "inset grouped" ro'yxat: sarlavha + yaxlit oq karta ichida qatorlar.
class GroupSection extends StatelessWidget {
  const GroupSection({
    super.key,
    this.title,
    this.trailing,
    required this.children,
  });
  final String? title;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final first = children.isEmpty ? null : children.first;
    final indent = first is GroupRow && first.icon != null ? 70.0 : 16.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null || trailing != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.xs,
              0,
              AppSpace.xs,
              AppSpace.sm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (title != null)
                  Expanded(
                    child: Text(
                      title!,
                      style: TextStyle(
                        fontSize: AppFont.titleLarge,
                        fontWeight: FontWeight.w700,
                        color: context.appPalette.text,
                      ),
                    ),
                  ),
                ?trailing,
              ],
            ),
          ),
        Material(
          color: context.appPalette.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) Divider(indent: indent, height: 0.5),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Guruh qatori: rangli ikonka, nom, o'ng tomonda qiymat va ›.
class GroupRow extends StatelessWidget {
  const GroupRow({
    super.key,
    required this.title,
    this.icon,
    this.iconColor,
    this.value,
    this.valueColor,
    this.subtitle,
    this.onTap,
    this.onLongPress,
    this.badge = 0,
  });
  final String title;
  final IconData? icon;
  final Color? iconColor;

  /// Belgi burchagida qizil raqam (0 — ko'rinmaydi).
  final int badge;
  final String? value;
  final Color? valueColor;
  final String? subtitle;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  static const _valueStyle = TextStyle(
    fontSize: AppFont.titleLarge,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  double _valueWidth(BuildContext context) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: DefaultTextStyle.of(context).style.merge(_valueStyle),
      ),
      textDirection: TextDirection.ltr,
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = this.iconColor ?? context.appPalette.accent;
    final valueColor = this.valueColor ?? context.appPalette.text;
    return InkWell(
      onTap: onTap,
      onLongPress: onLongPress == null
          ? null
          : () {
              HapticFeedback.mediumImpact();
              onLongPress!();
            },
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 66),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpace.lg,
            AppSpace.md,
            AppSpace.md,
            AppSpace.md,
          ),
          // Nom ustuvor: qiymat qisqa bo'lsa o'ngda, uzun bo'lsa nom ostida.
          child: LayoutBuilder(
            builder: (context, box) {
              // Uzun summa nomni siqib qo'ymasin: sig'masa nom ostiga tushadi.
              final below =
                  value != null && _valueWidth(context) > box.maxWidth * 0.42;
              final valueText = value == null
                  ? null
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: below
                          ? Alignment.centerLeft
                          : Alignment.centerRight,
                      child: Text(
                        value!,
                        maxLines: 1,
                        style: _valueStyle.copyWith(color: valueColor),
                      ),
                    );
              return Row(
                children: [
                  if (icon != null) ...[
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        IconBadge(icon: icon!, color: iconColor, size: 38),
                        if (badge > 0)
                          Positioned(
                            top: -6,
                            right: -6,
                            child: Container(
                              constraints: const BoxConstraints(minWidth: 22),
                              height: 22,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: context.appPalette.danger,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.md,
                                ),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                '$badge',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: AppFont.caption,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: AppSpace.lg),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          unbroken(title),
                          style: TextStyle(
                            fontSize: AppFont.title,
                            fontWeight: FontWeight.w500,
                            color: context.appPalette.text,
                          ),
                        ),
                        if (subtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpace.xxs),
                            child: Text(
                              unbroken(subtitle!),
                              style: TextStyle(
                                fontSize: AppFont.label,
                                color: context.appPalette.muted,
                              ),
                            ),
                          ),
                        if (below && valueText != null)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpace.xs),
                            child: valueText,
                          ),
                      ],
                    ),
                  ),
                  if (!below && valueText != null) ...[
                    const SizedBox(width: AppSpace.md),
                    valueText,
                  ],
                  const SizedBox(width: AppSpace.xs),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
