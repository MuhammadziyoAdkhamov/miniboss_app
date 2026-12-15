import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/app_localizations.dart';
import '../auth/permissions.dart';
import 'fields.dart';

/// Formadagi filial maydoni: faqat filial aniq bo'lmaganda (Boshliq
/// "Hammasi"da) ko'rinadi. [value] — formaning tanlovi.
class FilialFormField extends ConsumerWidget {
  const FilialFormField({
    super.key,
    required this.value,
    required this.onChanged,
    this.serverError,
  });

  final int? value;
  final ValueChanged<int?> onChanged;
  final String? serverError;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(createFilialProvider) != null) return const SizedBox.shrink();
    final filials = ref.watch(filialsProvider).value ?? const [];
    return AppDropdown<int>(
      label: AppL10n.of(context).filialLabel,
      required: true,
      value: value,
      items: [for (final f in filials) f.id],
      itemLabel: (id) => filials.firstWhere((f) => f.id == id).name,
      serverError: serverError,
      onChanged: onChanged,
    );
  }
}
