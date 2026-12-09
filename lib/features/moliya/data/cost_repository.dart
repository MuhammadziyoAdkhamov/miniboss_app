import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utils/format.dart';
import '../domain/cost_engine.dart';

/// Hamma model tannarxi (faqat bos; boshqalarga server 403 beradi).
/// Serversiz (demo) rejimda — null.
final modelCostsProvider = FutureProvider<Map<int, ModelCost>?>((ref) async {
  if (!ref.watch(apiModeProvider)) return null;
  final dio = ref.watch(dioProvider);
  final rows = await apiCall(
    () async => asRows((await dio.get('/hisobotlar/tannarxlar')).data),
  );
  return {
    for (final r in rows) asInt(r['model_id']) ?? 0: ModelCost.fromJson(r),
  };
});

/// Mato qoldig'i va tayyor mahsulot qiymati. Kalit — filial (null: umumiy).
final stockValueProvider = FutureProvider.autoDispose
    .family<StockValue?, int?>((ref, branch) async {
      if (!ref.watch(apiModeProvider)) return null;
      final dio = ref.watch(dioProvider);
      return apiCall(
        () async => StockValue.fromJson(
          (await dio.get(
                '/hisobotlar/ombor-qiymati',
                queryParameters: {'filial_id': ?branch},
              )).data
              as Map<String, dynamic>,
        ),
      );
    });

/// Jarayon: bo'lim × model (komplekt hisobida). Serverda hisoblanadi —
/// butun ish tarixini telefonga yuklamaydi.
final processProvider = FutureProvider.autoDispose
    .family<List<ProcessRow>, ({int? branch, DateTime from, DateTime to})>((
      ref,
      q,
    ) async {
      if (!ref.watch(apiModeProvider)) return const [];
      final dio = ref.watch(dioProvider);
      final rows = await apiCall(
        () async => asRows(
          (await dio.get(
            '/hisobotlar/jarayon',
            queryParameters: {
              'dan': apiDate(q.from),
              'gacha': apiDate(q.to),
              'filial_id': ?q.branch,
            },
          )).data,
        ),
      );
      return [for (final r in rows) ProcessRow.fromJson(r)];
    });
