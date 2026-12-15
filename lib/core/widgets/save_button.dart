import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/tokens.dart';

/// Ekran pastidagi butun kenglikdagi asosiy tugma.
/// Saqlanayotganda o'chiq va ichida yuklanish belgisi aylanadi.
class SaveButton extends StatelessWidget {
  const SaveButton({
    super.key,
    required this.onPressed,
    this.saving = false,
    this.label,
  });

  /// `null` bo'lsa tugma o'chiq (masalan, qoldiqdan oshganda).
  final VoidCallback? onPressed;
  final bool saving;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final text = label ?? AppL10n.of(context).commonSave;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.lg,
          AppSpace.sm,
          AppSpace.lg,
          AppSpace.lg,
        ),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: FilledButton(
            onPressed: saving ? null : onPressed,
            child: saving
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(text),
          ),
        ),
      ),
    );
  }
}
