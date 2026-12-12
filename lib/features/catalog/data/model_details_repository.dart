import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';

/// Bos uchun modelning qo'shimcha ma'lumotlari: kod, qo'shimcha xizmat,
/// nastel (bichuv bo'lmaganda taxminiy material hisobi uchun), komplekt
/// tarkibi (qismlar — mahsulot turi id'lari; narx shularga bo'linadi).
class ModelDetails {
  const ModelDetails({
    this.code,
    this.tarkib,
    this.tarkibLegacy = false,
    this.extraName,
    this.extraPrice,
    this.nastelKg,
    this.nastelPcs,
    this.nastelFabricId,
    this.keepCode = false,
    this.keepNastel = false,
  });

  /// Kod yuborilmaydi (serverda o'zgarmaydi) — narx sahifasidan saqlashda.
  final bool keepCode;

  /// Nastel yuborilmaydi (serverda o'zgarmaydi) — model formasidan saqlashda.
  final bool keepNastel;

  final String? code;

  /// Komplekt qismlari (mahsulot turi id). null — o'zgartirilmaydi.
  final List<int>? tarkib;

  /// Serverdagi tarkibda eski "dvoyka/troyka" yozuvi bor (qism id emas).
  final bool tarkibLegacy;
  final String? extraName;
  final Decimal? extraPrice;
  final Decimal? nastelKg;
  final int? nastelPcs;
  final int? nastelFabricId;

  static Decimal? _dec(Object? v) => v == null ? null : Decimal.tryParse('$v');

  factory ModelDetails.fromJson(Map<String, dynamic> j) => ModelDetails(
    code: j['model_code'] as String?,
    // Eski "dvoyka/troyka" yozuvlari qism emas — olinmaydi.
    tarkib: [
      for (final t in (j['tarkib'] as List?) ?? const [])
        if (t is int) t,
    ],
    tarkibLegacy: ((j['tarkib'] as List?) ?? const []).any((t) => t is! int),
    extraName: j['qoshimcha_xizmat_nomi'] as String?,
    extraPrice: _dec(j['qoshimcha_xizmat_narxi']),
    nastelKg: _dec(j['nastel_kg']),
    nastelPcs: (j['nastel_dona'] as num?)?.toInt(),
    nastelFabricId: (j['nastel_mato_id'] as num?)?.toInt(),
  );

  /// PUT /modellar/{id} tanasi. Bo'sh qiymat null bo'lib ketadi (tozalaydi).
  /// [tarkib] null — yuborilmaydi; [extraName] va [extraPrice] ikkalasi null
  /// — qo'shimcha xizmat yuborilmaydi (o'zgarmaydi).
  Map<String, dynamic> toJson() {
    final name = extraName?.trim();
    final hasExtra = name != null && name.isNotEmpty;
    final keepExtra = extraName == null && extraPrice == null;
    return {
      if (!keepCode)
        'model_code': (code?.trim().isEmpty ?? true) ? null : code!.trim(),
      'tarkib': ?tarkib,
      if (!keepExtra) ...{
        'qoshimcha_xizmat_nomi': hasExtra ? name : null,
        'qoshimcha_xizmat_narxi': hasExtra
            ? (extraPrice ?? Decimal.zero).toString()
            : '0',
      },
      if (!keepNastel) ...{
        'nastel_kg': nastelKg != null && nastelKg! > Decimal.zero
            ? nastelKg.toString()
            : null,
        'nastel_dona': nastelPcs != null && nastelPcs! > 0 ? nastelPcs : null,
        'nastel_mato_id': nastelFabricId,
      },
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
