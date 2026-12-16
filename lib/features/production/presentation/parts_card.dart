import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../../core/format/money.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/paged_list.dart';
import '../../../core/widgets/ios_kit.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/stage_style.dart' hide Avatar;
import '../../../theme/tokens.dart';
import '../data/production_repository.dart';
import '../domain/production.dart';

/// Hodim qismlab tikkan model: har qism soni, nechta komplekt to'lgani va
/// qaysi qism yetmayotgani (daftardagi K, I, F qatorlari).
class PartsCard extends StatelessWidget {
  const PartsCard({
    super.key,
    required this.card,
    required this.stage,
    required this.onAdd,
    required this.onEntries,
  });

  final PartCard card;
  final Stage stage;
  final VoidCallback? onAdd;
  final VoidCallback onEntries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final missing = card.missing;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(card.label, style: theme.textTheme.titleLarge),
              const SizedBox(height: AppSpace.xs),
              Text(
                unbroken('${groupDigits(card.komplekt)} komplekt'),
                style: TextStyle(
                  fontSize: AppFont.headlineLarge,
                  fontWeight: FontWeight.w800,
                  color: context.inkOf(stage.color),
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              for (final p in card.parts)
                ValueLine(
                  p.part,
                  p.left > 0
                      ? '${groupDigits(p.qty)} dona (${groupDigits(p.left)} tasi kutyapti)'
                      : '${groupDigits(p.qty)} dona',
                ),
              if (missing.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Yetmayapti: ${missing.map((m) => '${m.$1} ${groupDigits(m.$2)} ta').join(', ')}',
                    style: TextStyle(
                      fontSize: AppFont.bodyLarge,
                      fontWeight: FontWeight.w700,
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(54),
                      ),
                      onPressed: onEntries,
                      child: const FittedBox(child: Text('Yozuvlar')),
                    ),
                  ),
                  if (onAdd != null) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          backgroundColor: stage.color,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: onAdd,
                        child: const FittedBox(child: Text("Qism qo'shish")),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Qism yozuvlari; adashib yozilgani shu yerda o'chiriladi. O'chirilsa `true`.
Future<bool> showPartEntries(
  BuildContext context, {
  required PartCard card,
  required bool readOnly,
}) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _EntriesSheet(card: card, readOnly: readOnly),
    ) ??
    false;

class _EntriesSheet extends ConsumerStatefulWidget {
  const _EntriesSheet({required this.card, required this.readOnly});

  final PartCard card;
  final bool readOnly;

  @override
  ConsumerState<_EntriesSheet> createState() => _EntriesSheetState();
}

class _EntriesSheetState extends ConsumerState<_EntriesSheet> {
  bool _busy = false;

  Future<void> _delete(PartEntry e) async {
    if (_busy) return;
    final ok = await confirmAction(
      context,
      title: "Yozuv o'chirilsinmi?",
      body:
          '${widget.card.label}: ${e.part}, ${groupDigits(e.qty)} dona. '
          "Shu qism bilan to'lgan komplekt bo'lsa, uning puli ham ayiriladi.",
      confirmLabel: "O'chirish",
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final deleted = await runAction(
      context,
      () => ref.read(productionRepositoryProvider).deletePart(e.id),
      success: "O'chirildi",
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (deleted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final entries = widget.card.entries;
    return ListView(
      shrinkWrap: true,
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      children: [
        Text(widget.card.label, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        if (entries.isEmpty)
          Text("Shu oyda yozuv yo'q", style: theme.textTheme.bodyLarge),
        for (final e in entries)
          ListTile(
            minTileHeight: 60,
            contentPadding: EdgeInsets.zero,
            title: Text(
              unbroken('${e.part} · ${groupDigits(e.qty)} dona'),
              style: const TextStyle(
                fontSize: AppFont.bodyLarge,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              formatDate(parseApiDate(e.date) ?? today()),
              style: const TextStyle(fontSize: 16),
            ),
            trailing: widget.readOnly
                ? null
                : IconButton(
                    tooltip: "O'chirish",
                    icon: Icon(
                      CupertinoIcons.trash,
                      color: theme.colorScheme.error,
                    ),
                    onPressed: _busy ? null : () => _delete(e),
                  ),
          ),
      ],
    );
  }
}
