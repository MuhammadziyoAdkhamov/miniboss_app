import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/dio_client.dart';
import '../../core/auth/permissions.dart';
import '../../data/repositories.dart';
import '../../core/format/date.dart';
import 'domain/sale.dart';

/// Sotuvchi zaxirasi (`GET /seller/stock`, 3 filial).
final sellerStockProvider = FutureProvider.autoDispose<List<SellerStockRow>>(
  (ref) => ref.watch(salesRepositoryProvider).sellerStock(),
);

/// Tayyor mahsulot qoldig'i (`GET /stock`), tanlangan filial bo'yicha.
final finishedStockProvider = FutureProvider.autoDispose<List<StockRow>>((ref) {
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

/// Bir kunlik tushum va sotilgan dona.
typedef DayTotals = ({DateTime day, int revenue, int sold});

/// Oxirgi 7 kunning faol sotuvlari (`GET /sales?from&to&status=active`).
///
/// `/stats/overview` javobi kalitlari spetsifikatsiyada yo'q va "Bugungi
/// tushum" 0 bo'lib qolardi. Shuning uchun son sotuvlarning o'zidan olinadi:
/// har sotuvning `total_uzs` (filial tanlansa — shu filial qatorlari
/// `amount_uzs`) va qatorlar `qty` yig'indisi.
final weekSalesProvider = FutureProvider.autoDispose<List<Sale>>((ref) async {
  final repo = ref.watch(salesRepositoryProvider).sales;
  final t = today();
  final query = <String, dynamic>{
    'status': 'active',
    'from': apiDate(t.subtract(const Duration(days: 6))),
    'to': apiDate(t),
    'filial_id': ref.watch(selectedFilialProvider),
    'limit': 500,
  };
  final out = <Sale>[];
  for (var page = 1; page <= 20; page++) {
    final p = await repo.list({...query, 'page': page});
    out.addAll(p.items);
    if (p.items.isEmpty || out.length >= p.total) break;
  }
  return out.where((s) => !s.isCancelled).toList();
});

/// Sotuv qatorlari: filial tanlansa faqat shu filialniki.
Iterable<SaleItem> _items(Sale s, int? filial) =>
    filial == null ? s.items : s.items.where((i) => i.filialId == filial);

int _saleSum(Sale s, int? filial) => filial == null
    ? s.totalUzs
    : _items(s, filial).fold(0, (a, i) => a + i.amountUzs);

/// Oxirgi 7 kun, eskisidan bugungacha.
final weekRevenueProvider = FutureProvider.autoDispose<List<DayTotals>>((
  ref,
) async {
  final sales = await ref.watch(weekSalesProvider.future);
  final filial = ref.watch(selectedFilialProvider);
  final t = today();
  return [
    for (var i = 6; i >= 0; i--)
      () {
        final d = t.subtract(Duration(days: i));
        final key = apiDate(d);
        final day = sales.where((s) => s.date == key);
        return (
          day: d,
          revenue: day.fold(0, (a, s) => a + _saleSum(s, filial)),
          sold: day.fold(
            0,
            (a, s) => a + _items(s, filial).fold(0, (b, i) => b + i.qty),
          ),
        );
      }(),
  ];
});

/// Bugungi tushum va sotilgan dona.
final todaySalesProvider = FutureProvider.autoDispose<DayTotals>(
  (ref) async => (await ref.watch(weekRevenueProvider.future)).last,
);

/// Har filialning bugungi tushumi (sotuv qatorlari `filial_id` bo'yicha).
final filialRevenueTodayProvider = FutureProvider.autoDispose<Map<int, int>>((
  ref,
) async {
  final sales = await ref.watch(weekSalesProvider.future);
  final key = apiDate(today());
  final out = <int, int>{};
  for (final s in sales.where((s) => s.date == key)) {
    for (final i in s.items) {
      out[i.filialId] = (out[i.filialId] ?? 0) + i.amountUzs;
    }
  }
  return out;
});

/// Sotuv saqlangach yoki bekor qilingach: zaxira va tushum yangilansin.
void invalidateAfterSale(WidgetRef ref) {
  invalidateStocks(ref);
  ref.invalidate(weekSalesProvider);
}
