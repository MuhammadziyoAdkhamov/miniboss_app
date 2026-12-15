import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/widgets/async_body.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';

class SellerStockScreen extends ConsumerWidget {
  const SellerStockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    return SectionScaffold(
      section: AppSection.sellerStock,
      title: l.sectionSellerStock,
      body: EmptyState(text: l.placeholderSoon),
    );
  }
}
