import 'package:decimal/decimal.dart';

class StockRow {
  const StockRow({
    required this.modelId,
    required this.typeId,
    this.colorId,
    this.sizeId,
    required this.quantity,
  });
  final int modelId;
  final int typeId;
  final int? colorId;
  final int? sizeId;
  final int quantity;
}

class Customer {
  const Customer({required this.id, required this.name, this.phone});
  final int id;
  final String name;
  final String? phone;
}

class SaleDraft {
  const SaleDraft({
    required this.modelId,
    required this.typeId,
    this.colorId,
    this.sizeId,
    required this.quantity,
    this.customerId,
    this.note,
    this.price,
    this.orderId,
  });
  final int modelId;
  final int typeId;
  final int? colorId;
  final int? sizeId;
  final int quantity;
  final int? customerId;
  final int? orderId;
  final String? note;
  final Decimal? price;
}

class SaleRecord {
  const SaleRecord({
    required this.id,
    required this.date,
    required this.modelId,
    required this.typeId,
    this.colorId,
    this.sizeId,
    required this.quantity,
    this.customerId,
    this.note,
    this.price,
    this.branchId,
    this.costSnapshot,
    this.kitId,
  });
  final int id;

  /// Sotuv paytidagi 1 dona tannarxi (komplekt sotuvida server yozadi);
  /// null yoki 0 — joriy tannarx ishlatiladi.
  final Decimal? costSnapshot;

  /// Komplekt sotuvi: hamma qism qatorlari bir xil uuid (tarixda bitta qator).
  final String? kitId;

  /// Qaysi filial omboridan sotildi (server `filial_id`).
  final int? branchId;
  final DateTime date;
  final int modelId;
  final int typeId;
  final int? colorId;
  final int? sizeId;
  final int quantity;
  final int? customerId;
  final String? note;
  final Decimal? price;

  Decimal? get total =>
      price == null ? null : price! * Decimal.fromInt(quantity);
}

/// Tayyor mahsulot soni komplekt bo'yicha: model tarkibidagi qismlar
/// (qoldiqda bori) — rang/razmer kesimida eng kam qism. Kofta 10 + Ishton 8
/// → 8 ta (20 emas).
int stockSetCount(Iterable<StockRow> rows) {
  final parts = <int, Set<int>>{};
  final by = <(int, int?, int?), Map<int, int>>{};
  for (final r in rows) {
    parts.putIfAbsent(r.modelId, () => {}).add(r.typeId);
    final m = by.putIfAbsent((r.modelId, r.colorId, r.sizeId), () => {});
    m[r.typeId] = (m[r.typeId] ?? 0) + r.quantity;
  }
  var total = 0;
  for (final MapEntry(key: (model, _, _), value: m) in by.entries) {
    total += parts[model]!
        .map((t) => m[t] ?? 0)
        .reduce((a, b) => a < b ? a : b);
  }
  return total;
}

/// Tayyor mahsulot (model, rang) kesimida. `type == null` — to'liq komplekt
/// ([stockSetCount] bilan bir xil qoida; bir qismli modelda — sonning o'zi).
/// Juftlashmay qolgan qism alohida qator (`type` bilan): u ham sotiladi,
/// shuning uchun yashirilmaydi.
List<({int model, int? color, int? type, int quantity})> readyStockLines(
  Iterable<StockRow> rows,
) {
  final parts = <int, Set<int>>{};
  final by = <(int, int?, int?), Map<int, int>>{};
  for (final r in rows) {
    parts.putIfAbsent(r.modelId, () => {}).add(r.typeId);
    final m = by.putIfAbsent((r.modelId, r.colorId, r.sizeId), () => {});
    m[r.typeId] = (m[r.typeId] ?? 0) + r.quantity;
  }
  final result = <(int, int?, int?), int>{};
  void add((int, int?, int?) key, int n) {
    if (n > 0) result.update(key, (v) => v + n, ifAbsent: () => n);
  }

  for (final MapEntry(key: (model, color, _), value: m) in by.entries) {
    final n = parts[model]!
        .map((t) => m[t] ?? 0)
        .reduce((a, b) => a < b ? a : b);
    add((model, color, null), n);
    for (final MapEntry(key: type, value: q) in m.entries) {
      add((model, color, type), q - n);
    }
  }
  return [
    for (final MapEntry(key: (model, color, type), value: q) in result.entries)
      (model: model, color: color, type: type, quantity: q),
  ];
}

/// Sotilgan son komplekt bo'yicha: bir sotuvdagi qismlar (bir kun, mijoz,
/// model, rang, razmer) bitta mahsulot — eng ko'p qism soni.
int saleSetCount(Iterable<SaleRecord> sales) {
  final by = <Object, Map<int, int>>{};
  for (final s in sales) {
    final m = by.putIfAbsent((
      s.date,
      s.customerId,
      s.modelId,
      s.colorId,
      s.sizeId,
    ), () => {});
    m[s.typeId] = (m[s.typeId] ?? 0) + s.quantity;
  }
  return by.values.fold(
    0,
    (a, m) => a + m.values.reduce((x, y) => x > y ? x : y),
  );
}
