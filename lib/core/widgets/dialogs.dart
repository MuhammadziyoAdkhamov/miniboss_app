import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// O'chirishdan oldin tasdiq: nima o'chirilishi yoziladi.
Future<bool> confirmDelete(BuildContext context, String what) async {
  final l = AppL10n.of(context);
  return confirmAction(
    context,
    title: l.confirmDeleteTitle,
    body: l.confirmDeleteBody(what),
    confirmLabel: l.commonDelete,
    destructive: true,
  );
}

/// Umumiy tasdiq oynasi.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  String? body,
  required String confirmLabel,
  bool destructive = false,
}) async {
  final l = AppL10n.of(context);
  final scheme = Theme.of(context).colorScheme;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: body == null ? null : Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l.commonCancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: destructive
              ? TextButton.styleFrom(foregroundColor: scheme.error)
              : null,
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// Bosib turish menyusidagi bitta amal.
class LongPressAction {
  const LongPressAction({
    required this.label,
    required this.icon,
    required this.onTap,
    this.destructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool destructive;
}

/// Bosib turish menyusi (pastdan chiqadi).
Future<void> showActionsSheet(
  BuildContext context, {
  String? title,
  required List<LongPressAction> actions,
}) async {
  if (actions.isEmpty) return;
  final scheme = Theme.of(context).colorScheme;
  final picked = await showModalBottomSheet<LongPressAction>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                title,
                style: Theme.of(ctx).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
            ),
          for (final a in actions)
            ListTile(
              minTileHeight: 56,
              leading: Icon(a.icon, color: a.destructive ? scheme.error : null),
              title: Text(
                a.label,
                style: a.destructive ? TextStyle(color: scheme.error) : null,
              ),
              onTap: () => Navigator.pop(ctx, a),
            ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
  picked?.onTap();
}
