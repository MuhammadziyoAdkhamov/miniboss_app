import 'dart:math' as math;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import 'failure_text.dart';

/// "Tafsilot" oynasidagi bitta yozuv: sana, amal, kim va qiymat.
@immutable
class DetailRow {
  const DetailRow({
    required this.date,
    required this.title,
    this.subtitle,
    required this.value,
    required this.amount,
    this.onTap,
  });

  /// Ko'rinadigan sana (`dd.MM.yyyy`); bo'sh bo'lsa ko'rsatilmaydi.
  final String date;

  /// Amal yoki model nomi.
  final String title;

  /// Kim / qo'shimcha izoh (ixtiyoriy).
  final String? subtitle;

  /// Formatlangan qiymat: "+12 dona", "180 000 so'm".
  final String value;

  /// "Jami" uchun son ([value] ning ishorali qiymati).
  final num amount;

  /// Manba yozuvga o'tish; oyna yopilgandan keyin chaqiriladi.
  final VoidCallback? onTap;
}

/// "Tafsilot" oynasi: bosilgan sonni tashkil qilgan yozuvlar va oxirida
/// qalin "Jami" qatori (yozuvlar [DetailRow.amount] yig'indisi).
///
/// [load] har ochilishda va "Qayta urinish" bosilganda chaqiriladi.
Future<void> showDetailSheet(
  BuildContext context, {
  required String title,
  required Future<List<DetailRow>> Function() load,
  required String Function(num total) formatTotal,
}) {
  final palette = context.appPalette;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (_) =>
        _DetailSheet(title: title, load: load, formatTotal: formatTotal),
  );
}

class _DetailSheet extends StatefulWidget {
  const _DetailSheet({
    required this.title,
    required this.load,
    required this.formatTotal,
  });

  final String title;
  final Future<List<DetailRow>> Function() load;
  final String Function(num total) formatTotal;

  @override
  State<_DetailSheet> createState() => _DetailSheetState();
}

class _DetailSheetState extends State<_DetailSheet> {
  late Future<List<DetailRow>> _future = widget.load();

  void _retry() => setState(() => _future = widget.load());

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.3,
      maxChildSize: 0.95,
      builder: (context, controller) => FutureBuilder<List<DetailRow>>(
        future: _future,
        builder: (context, snap) {
          final loading = snap.connectionState != ConnectionState.done;
          final error = snap.error;
          final rows = snap.data;
          final Widget body;
          if (loading) {
            body = const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: CircularProgressIndicator.adaptive()),
            );
          } else if (error != null) {
            body = SliverFillRemaining(
              hasScrollBody: false,
              child: _ErrorView(
                message: failureText(context, error),
                onRetry: _retry,
              ),
            );
          } else if (rows == null || rows.isEmpty) {
            body = SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Text(
                  "Yozuvlar yo'q",
                  style: TextStyle(color: palette.muted, fontSize: 15),
                ),
              ),
            );
          } else {
            body = SliverList.separated(
              itemCount: rows.length,
              itemBuilder: (_, i) => _RowTile(rows[i]),
              separatorBuilder: (_, _) =>
                  Divider(height: 1, indent: 16, color: palette.outline),
            );
          }
          return Column(
            children: [
              _Header(title: widget.title),
              Divider(height: 1, color: palette.outline),
              Expanded(
                child: CustomScrollView(
                  controller: controller,
                  slivers: [body],
                ),
              ),
              if (!loading && error == null && rows != null)
                _TotalRow(
                  text: widget.formatTotal(
                    rows.fold<num>(0, (sum, r) => sum + r.amount),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Tutqich, "Tafsilot" yorlig'i, sarlavha va yopish tugmasi.
class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 6, 10),
      child: Column(
        children: [
          Container(
            width: 36,
            height: 5,
            decoration: BoxDecoration(
              color: palette.chevron,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tafsilot',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: palette.muted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: palette.text,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Yopish',
                icon: Icon(
                  CupertinoIcons.xmark_circle_fill,
                  color: palette.chevron,
                  size: 28,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RowTile extends StatelessWidget {
  const _RowTile(this.row);

  final DetailRow row;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final theme = Theme.of(context);
    final caption = theme.textTheme.bodySmall?.copyWith(color: palette.muted);
    final sub = row.subtitle;
    final tap = row.onTap;
    return InkWell(
      onTap: tap == null
          ? null
          : () {
              Navigator.of(context).pop();
              tap();
            },
      child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (row.date.isNotEmpty) Text(row.date, style: caption),
                Text(
                  row.title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: palette.text,
                  ),
                ),
                if (sub != null && sub.isNotEmpty) Text(sub, style: caption),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            row.value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: row.amount < 0 ? palette.danger : palette.text,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    ),
    );
  }
}

/// Pastki qalin "Jami" qatori (doim ko'rinadi).
class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: palette.text,
      fontWeight: FontWeight.w700,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface2,
        border: Border(top: BorderSide(color: palette.outline)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          child: Row(
            children: [
              Expanded(child: Text('Jami', style: style)),
              const SizedBox(width: 12),
              Text(text, style: style),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            CupertinoIcons.exclamationmark_circle,
            size: 40,
            color: palette.danger,
          ),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.text, fontSize: 15),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: palette.accent,
              foregroundColor: palette.onAccent,
            ),
            onPressed: onRetry,
            child: const Text('Qayta urinish'),
          ),
        ],
      ),
    );
  }
}

/// Bosiladigan son: nuqtali tagchiziq bilan, bosilganda tafsilot ochiladi.
/// Berilgan [style] o'zgarmaydi; tagchiziq rangi — `palette.accent`.
class TappableNumber extends StatelessWidget {
  const TappableNumber({
    super.key,
    required this.text,
    required this.onTap,
    this.style,
    this.semanticLabel,
  });

  final String text;
  final VoidCallback onTap;
  final TextStyle? style;

  /// Ekran o'quvchi uchun matn (masalan "Teddi: 150 dona").
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final palette = context.appPalette;
    return Semantics(
      button: true,
      label: semanticLabel ?? text,
      hint: 'Tafsilot',
      excludeSemantics: true,
      onTap: onTap,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: CustomPaint(
            foregroundPainter: _DottedUnderlinePainter(palette.accent),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(text, style: style),
            ),
          ),
        ),
      ),
    );
  }
}

/// Matn ostidagi nuqtali chiziq.
class _DottedUnderlinePainter extends CustomPainter {
  const _DottedUnderlinePainter(this.color);

  final Color color;

  static const _dash = 2.0;
  static const _gap = 2.5;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    final y = size.height - 1;
    for (var x = 0.0; x < size.width; x += _dash + _gap) {
      canvas.drawLine(
        Offset(x, y),
        Offset(math.min(x + _dash, size.width), y),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DottedUnderlinePainter oldDelegate) =>
      oldDelegate.color != color;
}
