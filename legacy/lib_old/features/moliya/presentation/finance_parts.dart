import 'package:flutter/widgets.dart';

import '../../../core/widgets/ui.dart';
import '../data/finance_repository.dart';

/// Kelmagan qism nomi: "mato hisoboti", "qarzlar".
String financePartName(BuildContext c, FinancePart p) {
  final l = c.l10n;
  return switch (p) {
    FinancePart.sales => l.partSalesReport,
    FinancePart.fabric => l.partFabricReport,
    FinancePart.fabricMoves => l.partFabricMoves,
    FinancePart.salaryPayments => l.partSalaryPayments,
    FinancePart.debts => l.partDebts,
    FinancePart.purchases => l.partPurchases,
  };
}

/// "Yuklanmadi: mato hisoboti, qarzlar".
String financeMissingText(BuildContext c, Iterable<FinancePart> parts) =>
    c.l10n.dataMissing(
      [
        for (final p in FinancePart.values)
          if (parts.contains(p)) financePartName(c, p),
      ].join(', '),
    );
