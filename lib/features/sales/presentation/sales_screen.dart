import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/permissions.dart';
import '../../../core/widgets/async_body.dart';
import '../../../core/widgets/paged_query.dart';
import '../../../l10n/app_localizations.dart';
import '../../../routing/app_shell.dart';
import '../sales_providers.dart';
import '../sales_strings.dart';
import 'new_sale_screen.dart';
import 'sale_widgets.dart';

/// Sotuvlar tarixi (TZ 6.9). Sotuvchi: "Sotish" (3 qadam), bosib turib
/// "Bekor qilish". Boshliq: o'qish, tannarx va foyda ustunlari bilan.
class SalesScreen extends ConsumerWidget {
  const SalesScreen({super.key});

  Future<void> _newSale(BuildContext context, WidgetRef ref) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const NewSaleScreen()),
    );
    if (saved == true) {
      invalidateLists(ref);
      invalidateStocks(ref);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppL10n.of(context);
    final readOnly = ref.watch(readOnlyProvider(AppSection.sales));
    final filial = ref.watch(selectedFilialProvider);
    return SectionScaffold(
      section: AppSection.sales,
      title: l.sectionSales,
      fab: FloatingActionButton.extended(
        onPressed: () => _newSale(context, ref),
        icon: const Icon(Icons.shopping_bag_outlined),
        label: const Text(SalesStrings.sell),
      ),
      body: SalesList(
        params: {'filial_id': filial},
        canCancel: !readOnly,
        empty: EmptyState(
          text: SalesStrings.salesEmpty,
          icon: Icons.receipt_long_outlined,
          actionLabel: readOnly ? null : SalesStrings.sell,
          onAction: readOnly ? null : () => _newSale(context, ref),
        ),
      ),
    );
  }
}
