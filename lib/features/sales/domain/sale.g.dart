// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sale.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StockRow _$StockRowFromJson(Map<String, dynamic> json) => _StockRow(
  filialId: (json['filial_id'] as num).toInt(),
  modelId: (json['model_id'] as num).toInt(),
  modelName: json['model_name'] as String,
  qty: (json['qty'] as num).toInt(),
);

Map<String, dynamic> _$StockRowToJson(_StockRow instance) => <String, dynamic>{
  'filial_id': instance.filialId,
  'model_id': instance.modelId,
  'model_name': instance.modelName,
  'qty': instance.qty,
};

_StockMove _$StockMoveFromJson(Map<String, dynamic> json) => _StockMove(
  id: (json['id'] as num).toInt(),
  filialId: (json['filial_id'] as num?)?.toInt(),
  modelId: (json['model_id'] as num).toInt(),
  modelName: json['model_name'] as String?,
  qtyDelta: (json['qty_delta'] as num).toInt(),
  reason: json['reason'] as String,
  refId: (json['ref_id'] as num?)?.toInt(),
  date: json['date'] as String,
);

Map<String, dynamic> _$StockMoveToJson(_StockMove instance) =>
    <String, dynamic>{
      'id': instance.id,
      'filial_id': instance.filialId,
      'model_id': instance.modelId,
      'model_name': instance.modelName,
      'qty_delta': instance.qtyDelta,
      'reason': instance.reason,
      'ref_id': instance.refId,
      'date': instance.date,
    };

_FilialQty _$FilialQtyFromJson(Map<String, dynamic> json) => _FilialQty(
  filialId: (json['filial_id'] as num).toInt(),
  qty: (json['qty'] as num).toInt(),
);

Map<String, dynamic> _$FilialQtyToJson(_FilialQty instance) =>
    <String, dynamic>{'filial_id': instance.filialId, 'qty': instance.qty};

_SellerStockRow _$SellerStockRowFromJson(Map<String, dynamic> json) =>
    _SellerStockRow(
      modelId: (json['model_id'] as num).toInt(),
      modelName: json['model_name'] as String,
      thumbUrl: json['thumb_url'] as String?,
      qty: (json['qty'] as num).toInt(),
      byFilial:
          (json['by_filial'] as List<dynamic>?)
              ?.map((e) => FilialQty.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      price: json['price'] as String?,
      currency: json['currency'] as String?,
    );

Map<String, dynamic> _$SellerStockRowToJson(_SellerStockRow instance) =>
    <String, dynamic>{
      'model_id': instance.modelId,
      'model_name': instance.modelName,
      'thumb_url': instance.thumbUrl,
      'qty': instance.qty,
      'by_filial': instance.byFilial.map((e) => e.toJson()).toList(),
      'price': instance.price,
      'currency': instance.currency,
    };

_Client _$ClientFromJson(Map<String, dynamic> json) => _Client(
  id: (json['id'] as num).toInt(),
  fullName: json['full_name'] as String,
  phone: json['phone'] as String?,
  note: json['note'] as String?,
);

Map<String, dynamic> _$ClientToJson(_Client instance) => <String, dynamic>{
  'id': instance.id,
  'full_name': instance.fullName,
  'phone': instance.phone,
  'note': instance.note,
};

_SaleItem _$SaleItemFromJson(Map<String, dynamic> json) => _SaleItem(
  id: (json['id'] as num).toInt(),
  modelId: (json['model_id'] as num).toInt(),
  modelName: json['model_name'] as String?,
  filialId: (json['filial_id'] as num).toInt(),
  qty: (json['qty'] as num).toInt(),
  price: json['price'] as String,
  currency: json['currency'] as String,
  rate: json['rate'] as String?,
  priceUzs: (json['price_uzs'] as num).toInt(),
  amountUzs: (json['amount_uzs'] as num).toInt(),
  costUzs: (json['cost_uzs'] as num?)?.toInt(),
  profitUzs: (json['profit_uzs'] as num?)?.toInt(),
);

Map<String, dynamic> _$SaleItemToJson(_SaleItem instance) => <String, dynamic>{
  'id': instance.id,
  'model_id': instance.modelId,
  'model_name': instance.modelName,
  'filial_id': instance.filialId,
  'qty': instance.qty,
  'price': instance.price,
  'currency': instance.currency,
  'rate': instance.rate,
  'price_uzs': instance.priceUzs,
  'amount_uzs': instance.amountUzs,
  'cost_uzs': instance.costUzs,
  'profit_uzs': instance.profitUzs,
};

_Sale _$SaleFromJson(Map<String, dynamic> json) => _Sale(
  id: (json['id'] as num).toInt(),
  clientId: (json['client_id'] as num?)?.toInt(),
  clientName: json['client_name'] as String?,
  date: json['date'] as String,
  totalUzs: (json['total_uzs'] as num).toInt(),
  status: json['status'] as String,
  note: json['note'] as String?,
  items:
      (json['items'] as List<dynamic>?)
          ?.map((e) => SaleItem.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  costUzs: (json['cost_uzs'] as num?)?.toInt(),
  profitUzs: (json['profit_uzs'] as num?)?.toInt(),
  cancelledAt: json['cancelled_at'] as String?,
);

Map<String, dynamic> _$SaleToJson(_Sale instance) => <String, dynamic>{
  'id': instance.id,
  'client_id': instance.clientId,
  'client_name': instance.clientName,
  'date': instance.date,
  'total_uzs': instance.totalUzs,
  'status': instance.status,
  'note': instance.note,
  'items': instance.items.map((e) => e.toJson()).toList(),
  'cost_uzs': instance.costUzs,
  'profit_uzs': instance.profitUzs,
  'cancelled_at': instance.cancelledAt,
};
