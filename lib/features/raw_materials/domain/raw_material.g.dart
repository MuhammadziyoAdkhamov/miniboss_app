// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'raw_material.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RawMaterial _$RawMaterialFromJson(Map<String, dynamic> json) => _RawMaterial(
  id: (json['id'] as num).toInt(),
  filialId: (json['filial_id'] as num).toInt(),
  name: json['name'] as String,
  color: json['color'] as String?,
  weightKg: json['weight_kg'] as String,
  remainingKg: json['remaining_kg'] as String,
  usedKg: json['used_kg'] as String? ?? '0.000',
  pricePerKg: json['price_per_kg'] as String,
  currency: json['currency'] as String,
  rate: json['rate'] as String?,
  rateIsFallback: json['rate_is_fallback'] as bool? ?? false,
  totalUzs: (json['total_uzs'] as num).toInt(),
  date: json['date'] as String,
  note: json['note'] as String?,
);

Map<String, dynamic> _$RawMaterialToJson(_RawMaterial instance) =>
    <String, dynamic>{
      'id': instance.id,
      'filial_id': instance.filialId,
      'name': instance.name,
      'color': instance.color,
      'weight_kg': instance.weightKg,
      'remaining_kg': instance.remainingKg,
      'used_kg': instance.usedKg,
      'price_per_kg': instance.pricePerKg,
      'currency': instance.currency,
      'rate': instance.rate,
      'rate_is_fallback': instance.rateIsFallback,
      'total_uzs': instance.totalUzs,
      'date': instance.date,
      'note': instance.note,
    };

_CurrencyRate _$CurrencyRateFromJson(Map<String, dynamic> json) =>
    _CurrencyRate(
      date: json['date'] as String,
      usdUzs: json['usd_uzs'] as String,
      rateDate: json['rate_date'] as String,
      isFallback: json['is_fallback'] as bool? ?? false,
    );

Map<String, dynamic> _$CurrencyRateToJson(_CurrencyRate instance) =>
    <String, dynamic>{
      'date': instance.date,
      'usd_uzs': instance.usdUzs,
      'rate_date': instance.rateDate,
      'is_fallback': instance.isFallback,
    };
