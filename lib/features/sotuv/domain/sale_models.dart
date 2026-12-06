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
  });
  final int id;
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
