import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_colors.dart';
import '../utils/format.dart';
import 'ui.dart';

String somText(BuildContext c, Object? v) => '${fmtNum(v)} ${c.l10n.som}';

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
    borderRadius: BorderRadius.circular(22),
    child: InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      onLongPress: onLongPress,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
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
    this.padding = const EdgeInsets.all(16),
  });
  final String? title;
  final Widget? trailing;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Material(
    color: context.appPalette.surface,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: padding,
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (title != null || trailing != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    if (title != null)
                      Expanded(
                        child: Text(
                          title!,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 20,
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

class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.builder,
    this.onRetry,
  });
  final AsyncValue<T> value;
  final Widget Function(T data) builder;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (value.hasValue) return builder(value.requireValue);
    if (value.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.exclamationmark_circle,
                size: 44,
                color: context.appPalette.muted,
              ),
              const SizedBox(height: 12),
              Text(
                context.errorText(value.error!),
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 17, color: context.appPalette.muted),
              ),
              if (onRetry != null) ...[
                const SizedBox(height: 8),
                TextButton(onPressed: onRetry, child: Text(context.l10n.retry)),
              ],
            ],
          ),
        ),
      );
    }
    return const Padding(
      padding: EdgeInsets.all(24),
      child: Center(child: CupertinoActivityIndicator(radius: 14)),
    );
  }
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
          colors: [Color(0xFFA5A9B1), Color(0xFF858A93)],
        ),
      ),
      child: Text(
        context.tr(text),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 16,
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
    borderRadius: BorderRadius.circular(4),
    child: LinearProgressIndicator(
      value: (percent / 100).clamp(0, 1),
      minHeight: 6,
      backgroundColor: context.appPalette.surface2,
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

class MissingHint extends StatelessWidget {
  const MissingHint(this.fields, {super.key});
  final List<String> fields;

  @override
  Widget build(BuildContext context) => fields.isEmpty
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            context.l10n.chooseMissing(fields.join(', ').toLowerCase()),
            textAlign: TextAlign.center,
            style: TextStyle(color: context.appPalette.muted, fontSize: 16),
          ),
        );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, this.icon = CupertinoIcons.tray});
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(32),
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48, color: context.appPalette.chevron),
          const SizedBox(height: 12),
          Text(
            context.l10n.noData,
            style: TextStyle(fontSize: 17, color: context.appPalette.muted),
          ),
        ],
      ),
    ),
  );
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
        16,
        4,
        16,
        (withFab ? 100 : 32) + MediaQuery.paddingOf(context).bottom,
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
      content: Text(message, style: const TextStyle(fontSize: 17)),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(ctx.l10n.cancel),
        ),
        CupertinoDialogAction(
          isDefaultAction: true,
          isDestructiveAction: confirmLabel != null,
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmLabel ?? ctx.l10n.yes),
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
    title: Text(widget.title, style: const TextStyle(fontSize: 18)),
    content: Padding(
      padding: const EdgeInsets.only(top: 14),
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
          style: const TextStyle(fontSize: 18),
          decoration: InputDecoration(
            hintText: widget.label,
            fillColor: context.appPalette.surface,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 12,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: context.appPalette.outline),
            ),
          ),
        ),
      ),
    ),
    actions: [
      CupertinoDialogAction(
        onPressed: () => Navigator.pop(context),
        child: Text(context.l10n.cancel),
      ),
      CupertinoDialogAction(
        isDefaultAction: true,
        onPressed: _submit,
        child: Text(context.l10n.save),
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

class GoldTile extends StatelessWidget {
  const GoldTile({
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
  Widget build(BuildContext context) => GoldCard(
    onTap: onTap,
    selected: highlight,
    padding: const EdgeInsets.all(14),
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
                style: TextStyle(fontSize: 16, color: context.appPalette.muted),
              ),
              if (value != null)
                Text(
                  value!,
                  style: TextStyle(
                    fontSize: 24,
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

/// Asosiy harakat tugmasi (masalan, "Иш ёзиш").
class BigGoldAction extends StatelessWidget {
  const BigGoldAction({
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
    borderRadius: BorderRadius.circular(14),
    child: InkWell(
      borderRadius: BorderRadius.circular(14),
      highlightColor: Colors.black.withValues(alpha: 0.12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        child: Row(
          children: [
            Icon(icon, size: 28, color: context.appPalette.onAccent),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: context.appPalette.onAccent,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(
                        fontSize: 16,
                        color: context.appPalette.onAccent.withValues(
                          alpha: 0.85,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Icon(
              CupertinoIcons.chevron_forward,
              size: 20,
              color: context.appPalette.onAccent.withValues(alpha: 0.8),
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
            padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (title != null)
                  Expanded(
                    child: Text(
                      title!,
                      style: TextStyle(
                        fontSize: 22,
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
          borderRadius: BorderRadius.circular(12),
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
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
          // Qiymat qator kengligining ko'pi bilan 55% ini oladi: katta son va
          // katta shriftda kichrayadi (toshib ketmaydi), nom ustuvor qoladi.
          child: LayoutBuilder(
            builder: (context, box) => Row(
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
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF3B30),
                              borderRadius: BorderRadius.circular(11),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: Text(
                              '$badge',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 16),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w500,
                          color: context.appPalette.text,
                        ),
                      ),
                      if (subtitle != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            subtitle!,
                            style: TextStyle(
                              fontSize: 16,
                              color: context.appPalette.muted,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (value != null) ...[
                  const SizedBox(width: 10),
                  ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: box.maxWidth * 0.55),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        value!,
                        maxLines: 1,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          color: valueColor,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ],
                if (onTap != null)
                  Padding(
                    padding: EdgeInsets.only(left: 8),
                    child: Icon(
                      CupertinoIcons.chevron_forward,
                      size: 18,
                      color: context.appPalette.chevron,
                    ),
                  )
                else
                  const SizedBox(width: 4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
