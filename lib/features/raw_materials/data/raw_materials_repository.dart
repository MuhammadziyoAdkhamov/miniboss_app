import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/dio_client.dart';
import '../../../core/api/page.dart';
import '../../../core/format/date.dart';
import '../domain/raw_material.dart';

class RawMaterialsRepository {
  RawMaterialsRepository(this._api);

  final ApiClient _api;

  Future<PageOut<RawMaterial>> list({
    int? filialId,
    bool? inStock,
    String? q,
    DateTime? from,
    DateTime? to,
    int page = 1,
    int limit = 50,
  }) async {
    final json = await _api.get<Map<String, dynamic>>(
      '/raw-materials',
      query: {
        'filial_id': filialId,
        'in_stock': inStock,
        'q': q,
        'from': from == null ? null : apiDate(from),
        'to': to == null ? null : apiDate(to),
        'page': page,
        'limit': limit,
      },
    );
    return PageOut.fromJson(json, RawMaterial.fromJson);
  }

  Future<RawMaterial> create(Map<String, dynamic> body, String key) async =>
      RawMaterial.fromJson(
        await _api.post<Map<String, dynamic>>(
          '/raw-materials',
          data: body,
          idempotencyKey: key,
        ),
      );

  Future<RawMaterial> update(int id, Map<String, dynamic> body) async =>
      RawMaterial.fromJson(
        await _api.patch<Map<String, dynamic>>(
          '/raw-materials/$id',
          data: body,
        ),
      );

  Future<void> delete(int id) => _api.delete<dynamic>('/raw-materials/$id');

  Future<CurrencyRate> rate(DateTime date) async => CurrencyRate.fromJson(
    await _api.get<Map<String, dynamic>>(
      '/currency-rates',
      query: {'date': apiDate(date)},
    ),
  );
}

final rawMaterialsRepositoryProvider = Provider<RawMaterialsRepository>(
  (ref) => RawMaterialsRepository(ref.watch(apiClientProvider)),
);

/// Sana bo'yicha dollar kursi.
final currencyRateProvider = FutureProvider.family<CurrencyRate, String>(
  (ref, date) =>
      ref.watch(rawMaterialsRepositoryProvider).rate(DateTime.parse(date)),
);
