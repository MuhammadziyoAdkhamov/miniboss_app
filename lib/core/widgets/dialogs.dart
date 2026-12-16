import 'package:flutter/cupertino.dart';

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
  final ok = await showCupertinoDialog<bool>(
    context: context,
    barrierDismissible: true,
    builder: (ctx) => CupertinoAlertDialog(
      title: Text(title),
      content: body == null ? null : Text(body),
      actions: [
        CupertinoDialogAction(
          onPressed: () => Navigator.pop(ctx, false),
          // "Bekor qilish" emas: tasdiq tugmasi ham shunday bo'lishi mumkin.
          child: const Text("Yo'q"),
        ),
        CupertinoDialogAction(
          isDefaultAction: !destructive,
          isDestructiveAction: destructive,
          onPressed: () => Navigator.pop(ctx, true),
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
  final picked = await showCupertinoModalPopup<LongPressAction>(
    context: context,
    builder: (ctx) => CupertinoActionSheet(
      title: title == null ? null : Text(title),
      actions: [
        for (final x in actions)
          CupertinoActionSheetAction(
            isDestructiveAction: x.destructive,
            onPressed: () => Navigator.pop(ctx, x),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(x.icon, size: 22),
                const SizedBox(width: 10),
                Flexible(child: Text(x.label)),
              ],
            ),
          ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.pop(ctx),
        child: Text(AppL10n.of(ctx).commonCancel),
      ),
    ),
  );
  picked?.onTap();
}
