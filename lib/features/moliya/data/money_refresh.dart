import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'cost_repository.dart';
import 'finance_repository.dart';
import 'profit_provider.dart';

/// Ish, sotuv yoki ombor o'zgarsa bosning sonlari (foyda, tushum, tannarx,
/// ombor qiymati, jarayon) eskirib qoladi — bir joydan yangilanadi.
void refreshMoneyViews(Ref ref) {
  ref.invalidate(modelCostsProvider);
  ref.invalidate(stockValueProvider);
  ref.invalidate(processProvider);
  ref.invalidate(profitReportProvider);
  ref.invalidate(financeProvider);
  ref.invalidate(previousSalesProvider);
}
