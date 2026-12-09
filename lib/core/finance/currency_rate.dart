import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_exception.dart';
import '../network/api_mode.dart';
import '../network/dio_provider.dart';
import '../storage/settings.dart';
import '../utils/format.dart';

/// Dollar kursi (1 $ = N so'm).
class UsdRate {
  const UsdRate({required this.rate, required this.day, this.manual = false});
  final Decimal rate;

  /// Kurs qaysi kunniki (Markaziy bank sanasi yoki qo'lda kiritilgan kun).
  final DateTime day;

  /// Bos qo'lda kiritgan (avtomatik yangilanmaydi, bugun tugaguncha).
  final bool manual;

  /// So'm → $ (2 xonagacha).
  Decimal toUsd(Decimal som) =>
      (som / rate).toDecimal(scaleOnInfinitePrecision: 2);

  /// $ → so'm (tiyingacha).
  Decimal toSom(Decimal usd) => (usd * rate).round(scale: 2);
}

/// Kurs serverdan (`GET /kurs/usd`): server kuniga bir marta Markaziy
/// bankdan (cbu.uz) oladi — hamma telefon bitta kursni ishlatadi. Telefonda
/// faqat kesh: internet bo'lmasa oxirgi saqlangani. Bos qo'lda kiritsa
/// (`PUT /kurs/usd`) — shu kun hammada o'sha kurs.
class UsdRateNotifier extends AsyncNotifier<UsdRate?> {
  static const _kRate = 'usd_rate', _kDay = 'usd_rate_day';
  static const _kManual = 'usd_rate_manual';

  @override
  Future<UsdRate?> build() async {
    final saved = _saved();
    try {
      final fresh = ref.watch(apiModeProvider)
          ? await _fromServer()
          : await _fromCbu();
      await _save(fresh);
      return fresh;
    } on Object {
      return saved; // internetsiz — oxirgi saqlangan kurs
    }
  }

  Future<UsdRate> _fromServer() async {
    final j =
        (await ref.read(dioProvider).get<Map<String, dynamic>>('/kurs/usd'))
            .data!;
    return UsdRate(
      rate: Decimal.parse(j['kurs'].toString()),
      day: parseDay(j['sana'].toString()),
      manual: j['manba'] == 'qolda',
    );
  }

  /// Demo rejim (serversiz): to'g'ridan-to'g'ri Markaziy bankdan.
  Future<UsdRate> _fromCbu() async {
    final res = await Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
      ),
    ).get<List<dynamic>>('https://cbu.uz/uz/arkhiv-kursov-valyut/json/USD/');
    final j = res.data!.first as Map<String, dynamic>;
    final d = j['Date'].toString().split('.'); // 08.12.2026
    return UsdRate(
      rate: Decimal.parse(j['Rate'].toString()),
      day: DateTime(int.parse(d[2]), int.parse(d[1]), int.parse(d[0])),
    );
  }

  Future<void> _save(UsdRate r) async {
    final p = ref.read(sharedPrefsProvider);
    await p.setString(_kRate, r.rate.toString());
    await p.setString(_kDay, apiDate(r.day));
    await p.setBool(_kManual, r.manual);
  }

  UsdRate? _saved() {
    final p = ref.read(sharedPrefsProvider);
    final r = Decimal.tryParse(p.getString(_kRate) ?? '');
    final d = p.getString(_kDay);
    if (r == null || d == null) return null;
    return UsdRate(
      rate: r,
      day: parseDay(d),
      manual: p.getBool(_kManual) ?? false,
    );
  }

  /// Bos qo'lda kiritadi (masalan bozor kursi): serverda bugun uchun
  /// saqlanadi, boshqa telefonlar ham shuni oladi.
  Future<void> setManual(Decimal rate) async {
    var r = UsdRate(rate: rate, day: tashkentToday(), manual: true);
    if (ref.read(apiModeProvider)) {
      final j = await apiCall(
        () async => (await ref
                .read(dioProvider)
                .put<Map<String, dynamic>>(
                  '/kurs/usd',
                  data: {'kurs': rate.toString()},
                ))
            .data!,
      );
      r = UsdRate(
        rate: Decimal.parse(j['kurs'].toString()),
        day: parseDay(j['sana'].toString()),
        manual: true,
      );
    }
    await _save(r);
    state = AsyncData(r);
  }
}

final usdRateProvider = AsyncNotifierProvider<UsdRateNotifier, UsdRate?>(
  UsdRateNotifier.new,
);
