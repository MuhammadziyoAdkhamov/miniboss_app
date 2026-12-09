import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';

/// Bos uchun modelning qo'shimcha ma'lumotlari: kod, qo'shimcha xizmat,
/// nastel (bichuv bo'lmaganda taxminiy material hisobi uchun).
class ModelDetails {
  const ModelDetails({
    this.code,
    this.extraName,
    this.extraPrice,
    this.nastelKg,
    this.nastelPcs,
    this.nastelFabricId,
  });

  final String? code;
  final String? extraName;
  final Decimal? extraPrice;
  final Decimal? nastelKg;
  final int? nastelPcs;
  final int? nastelFabricId;

  static Decimal? _dec(Object? v) => v == null ? null : Decimal.tryParse('$v');

  factory ModelDetails.fromJson(Map<String, dynamic> j) => ModelDetails(
    code: j['model_code'] as String?,
    extraName: j['qoshimcha_xizmat_nomi'] as String?,
    extraPrice: _dec(j['qoshimcha_xizmat_narxi']),
    nastelKg: _dec(j['nastel_kg']),
    nastelPcs: (j['nastel_dona'] as num?)?.toInt(),
    nastelFabricId: (j['nastel_mato_id'] as num?)?.toInt(),
  );

  /// PUT /modellar/{id} tanasi. Bo'sh qiymat null bo'lib ketadi (tozalaydi).
  Map<String, dynamic> toJson() {
    final name = extraName?.trim();
    final hasExtra = name != null && name.isNotEmpty;
    return {
      'model_code': (code?.trim().isEmpty ?? true) ? null : code!.trim(),
      'qoshimcha_xizmat_nomi': hasExtra ? name : null,
      'qoshimcha_xizmat_narxi': hasExtra
          ? (extraPrice ?? Decimal.zero).toString()
          : '0',
      'nastel_kg': nastelKg != null && nastelKg! > Decimal.zero
          ? nastelKg.toString()
          : null,
      'nastel_dona': nastelPcs != null && nastelPcs! > 0 ? nastelPcs : null,
      'nastel_mato_id': nastelFabricId,
    };
  }
}

/// Hamma model (nofaol ham) bo'yicha id → tafsilot. Faqat API rejimida.
final modelDetailsProvider = FutureProvider<Map<int, ModelDetails>>((
  ref,
) async {
  if (!ref.watch(apiModeProvider)) return const {};
  final dio = ref.watch(dioProvider);
  final res = await apiCall(
    () => dio.get<List<dynamic>>(
      '/modellar',
      queryParameters: {'faqat_faol': false},
    ),
  );
  return {
    for (final m in res.data ?? const [])
      if (m is Map<String, dynamic>)
        (m['id'] as num).toInt(): ModelDetails.fromJson(m),
  };
});

Future<void> saveModelDetails(
  WidgetRef ref,
  int modelId,
  ModelDetails details,
) async {
  final dio = ref.read(dioProvider);
  await apiCall(
    () => dio.put<dynamic>('/modellar/$modelId', data: details.toJson()),
  );
  ref.invalidate(modelDetailsProvider);
}
