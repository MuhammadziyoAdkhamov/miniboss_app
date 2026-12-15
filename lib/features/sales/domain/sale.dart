import 'package:freezed_annotation/freezed_annotation.dart';

part 'sale.freezed.dart';
part 'sale.g.dart';

/// `StockRow`: filial omboridagi tayyor mahsulot.
@freezed
abstract class StockRow with _$StockRow {
  const factory StockRow({
    required int filialId,
    required int modelId,
    required String modelName,
    required int qty,
  }) = _StockRow;

  factory StockRow.fromJson(Map<String, dynamic> json) =>
      _$StockRowFromJson(json);
}

/// `MoveOut`: ombor harakati.
@freezed
abstract class StockMove with _$StockMove {
  const factory StockMove({
    required int id,
    int? filialId,
    required int modelId,
    String? modelName,
    required int qtyDelta,
    required String reason,
    int? refId,
    required String date,
  }) = _StockMove;

  factory StockMove.fromJson(Map<String, dynamic> json) =>
      _$StockMoveFromJson(json);
}

@freezed
abstract class FilialQty with _$FilialQty {
  const factory FilialQty({required int filialId, required int qty}) =
      _FilialQty;

  factory FilialQty.fromJson(Map<String, dynamic> json) =>
      _$FilialQtyFromJson(json);
}

/// `SellerStockRow`: sotuvchi zaxirasi (3 filial).
@freezed
abstract class SellerStockRow with _$SellerStockRow {
  const factory SellerStockRow({
    required int modelId,
    required String modelName,
    String? thumbUrl,
    required int qty,
    @Default([]) List<FilialQty> byFilial,
    String? price,
    String? currency,
  }) = _SellerStockRow;

  factory SellerStockRow.fromJson(Map<String, dynamic> json) =>
      _$SellerStockRowFromJson(json);
}

/// `ClientOut`.
@freezed
abstract class Client with _$Client {
  const factory Client({
    required int id,
    required String fullName,
    String? phone,
    String? note,
  }) = _Client;

  factory Client.fromJson(Map<String, dynamic> json) => _$ClientFromJson(json);
}

/// `SaleItemOut`.
@freezed
abstract class SaleItem with _$SaleItem {
  const factory SaleItem({
    required int id,
    required int modelId,
    String? modelName,
    required int filialId,
    required int qty,
    required String price,
    required String currency,
    String? rate,
    required int priceUzs,
    required int amountUzs,
    int? costUzs,
    int? profitUzs,
  }) = _SaleItem;

  factory SaleItem.fromJson(Map<String, dynamic> json) =>
      _$SaleItemFromJson(json);
}

/// `SaleOut`.
@freezed
abstract class Sale with _$Sale {
  const Sale._();

  const factory Sale({
    required int id,
    required int clientId,
    String? clientName,
    required String date,
    required int totalUzs,
    required String status,
    String? note,
    @Default([]) List<SaleItem> items,
    int? costUzs,
    int? profitUzs,
    String? cancelledAt,
  }) = _Sale;

  factory Sale.fromJson(Map<String, dynamic> json) => _$SaleFromJson(json);

  bool get isCancelled => status == 'cancelled';

  int get totalQty => items.fold(0, (a, i) => a + i.qty);
}
