import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/dio_client.dart';
import '../../core/auth/permissions.dart';
import '../../data/repositories.dart';
import 'domain/sale.dart';

/// Sotuvchi zaxirasi (`GET /seller/stock`, 3 filial).
final sellerStockProvider = FutureProvider.autoDispose<List<SellerStockRow>>(
  (ref) => ref.watch(salesRepositoryProvider).sellerStock(),
);

/// Tayyor mahsulot qoldig'i (`GET /stock`), tanlangan filial bo'yicha.
final finishedStockProvider = FutureProvider.autoDispose<List<StockRow>>((
  ref,
) {
  final filial = ref.watch(selectedFilialProvider);
  return ref.watch(salesRepositoryProvider).stock(filialId: filial);
});

/// Bitta sotuv (`GET /sales/{id}`), mahsulotlari bilan.
final saleDetailProvider = FutureProvider.autoDispose.family<Sale, int>(
  (ref, id) => ref.watch(salesRepositoryProvider).sales.get(id),
);

/// Dollar kursi (`GET /currency-rates?date=`).
class UsdRate {
  const UsdRate({required this.usdUzs, required this.rateDate});

  final Decimal usdUzs;
  final String rateDate;
}

final usdRateProvider = FutureProvider.autoDispose.family<UsdRate, String>((
  ref,
  date,
) async {
  final json = await ref
      .watch(apiClientProvider)
      .get<Map<String, dynamic>>('/currency-rates', query: {'date': date});
  return UsdRate(
    usdUzs: Decimal.parse(json['usd_uzs'].toString()),
    rateDate: (json['rate_date'] ?? json['date'] ?? date).toString(),
  );
});

/// Filial id → nomi.
final filialNamesProvider = Provider.autoDispose<Map<int, String>>((ref) {
  final list = ref.watch(filialsProvider).value ?? const [];
  return {for (final f in list) f.id: f.name};
});

/// Sotuv/bekor qilishdan keyin zaxiralarni yangilash.
void invalidateStocks(WidgetRef ref) {
  ref.invalidate(sellerStockProvider);
  ref.invalidate(finishedStockProvider);
}
