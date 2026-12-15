// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Expense _$ExpenseFromJson(Map<String, dynamic> json) => _Expense(
  id: (json['id'] as num).toInt(),
  filialId: (json['filial_id'] as num).toInt(),
  name: json['name'] as String,
  amount: json['amount'] as String,
  currency: json['currency'] as String,
  rate: json['rate'] as String?,
  rateIsFallback: json['rate_is_fallback'] as bool? ?? false,
  amountUzs: (json['amount_uzs'] as num).toInt(),
  date: json['date'] as String,
  note: json['note'] as String?,
);

Map<String, dynamic> _$ExpenseToJson(_Expense instance) => <String, dynamic>{
  'id': instance.id,
  'filial_id': instance.filialId,
  'name': instance.name,
  'amount': instance.amount,
  'currency': instance.currency,
  'rate': instance.rate,
  'rate_is_fallback': instance.rateIsFallback,
  'amount_uzs': instance.amountUzs,
  'date': instance.date,
  'note': instance.note,
};
