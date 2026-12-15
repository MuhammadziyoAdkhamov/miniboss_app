import 'package:freezed_annotation/freezed_annotation.dart';

part 'raw_material.freezed.dart';
part 'raw_material.g.dart';

/// `RawOut`: xomashyo loti. kg va narx satr ko'rinishida (`"12.500"`).
@freezed
abstract class RawMaterial with _$RawMaterial {
  const factory RawMaterial({
    required int id,
    required int filialId,
    required String name,
    String? color,
    required String weightKg,
    required String remainingKg,
    @Default('0.000') String usedKg,
    required String pricePerKg,
    required String currency,
    String? rate,
    @Default(false) bool rateIsFallback,
    required int totalUzs,
    required String date,
    String? note,
  }) = _RawMaterial;

  factory RawMaterial.fromJson(Map<String, dynamic> json) =>
      _$RawMaterialFromJson(json);
}

/// `RateOut`: dollar kursi.
@freezed
abstract class CurrencyRate with _$CurrencyRate {
  const factory CurrencyRate({
    required String date,
    required String usdUzs,
    required String rateDate,
    @Default(false) bool isFallback,
  }) = _CurrencyRate;

  factory CurrencyRate.fromJson(Map<String, dynamic> json) =>
      _$CurrencyRateFromJson(json);
}
