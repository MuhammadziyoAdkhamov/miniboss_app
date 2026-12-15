import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/work_models.dart';

/// Brak bor yoki tuzatilgan ish yozuvlari (server `brak=true`), yangilari birinchi.
/// Faqat serverdan: brak pulga ta'sir qiladi, shuning uchun internetsiz belgilanmaydi.
final defectEntriesProvider = FutureProvider<List<WorkEntry>>((ref) async {
  if (!ref.watch(apiModeProvider)) return const [];
  final dio = ref.watch(dioProvider);
  final res = await dio.get<Object?>(
    '/ish-yozuvlari',
    queryParameters: {'brak': true, 'limit': 2000},
  );
  return asRows(res.data).map(workEntryFromJson).toList();
});

final defectActionsProvider = Provider<DefectActions>(DefectActions.new);

class DefectActions {
  DefectActions(this._ref);
  final Ref _ref;
  Dio get _dio => _ref.read(dioProvider);

  /// Yaroqli donadan [n] tasini brak deb belgilaydi.
  Future<void> markDefect(int entryId, int n) => _post(entryId, 'brak', n);

  /// Brakdan [n] tasi to'g'irlandi: shu bosqichda yaroqli bo'ladi, ish haqi yozilmaydi.
  Future<void> markFixed(int entryId, int n) => _post(entryId, 'tuzatildi', n);

  Future<void> _post(int entryId, String action, int n) => apiCall(() async {
    await _dio.post<Object?>(
      '/ish-yozuvlari/$entryId/$action',
      data: {'soni': n},
    );
    _refresh();
  });

  void _refresh() {
    refreshWorkLists(_ref);
    _ref.invalidate(defectEntriesProvider);
  }
}
