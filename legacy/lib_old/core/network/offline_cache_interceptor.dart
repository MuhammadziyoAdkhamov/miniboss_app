import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../data/local/database.dart';
import '../utils/format.dart';

/// Har bir muvaffaqiyatli GET javobini telefon xotirasiga (drift `meta`)
/// yozib qo'yadi. Internet yo'q yoki server ishlamay turgan paytda xuddi shu
/// so'rovga oxirgi saqlangan javob qaytariladi — ekranlar bo'sh qolmaydi.
///
/// Chiqishda (`AppDatabase.wipe`) hammasi o'chadi, boshqa xodim ko'rmaydi.
/// Fayl (bytes) javoblari saqlanmaydi.
class OfflineCacheInterceptor extends Interceptor {
  OfflineCacheInterceptor(this._db, {this.userId});

  final AppDatabase Function() _db;

  /// Joriy foydalanuvchi id'si: kalitga qo'shiladi, shunda bir xodimning
  /// saqlangan javobi boshqasiga (offline paytda) ko'rsatilmaydi.
  final Object? Function()? userId;

  /// `extra` dagi belgi: javob xotiradan olingan.
  static const fromCache = 'offline_cache';

  /// "Bugun" javoblari faqat o'sha kuni ishlatiladi: kechagi son bugungidek
  /// ko'rinib qolmasin.
  String _key(RequestOptions o) {
    final id = userId;
    final u = id == null ? '' : 'u${id() ?? '-'}:';
    return o.path.contains('bugun')
        ? 'http:$u${apiDate(tashkentToday())}:${o.uri}'
        : 'http:$u${o.uri}';
  }

  /// Testlar uchun: so'rovning xotiradagi kaliti.
  @visibleForTesting
  String keyFor(RequestOptions o) => _key(o);

  static bool _cacheable(RequestOptions o) =>
      o.method.toUpperCase() == 'GET' &&
      o.responseType == ResponseType.json &&
      !o.path.contains('/auth/');

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final o = response.requestOptions;
    final code = response.statusCode ?? 0;
    if (_cacheable(o) && code >= 200 && code < 300 && response.data != null) {
      unawaited(_save(_key(o), response.data));
    }
    handler.next(response);
  }

  Future<void> _save(String key, Object? data) async {
    try {
      await _db().setMeta(key, jsonEncode(data));
    } on Object {
      // Xotiraga yozilmasa ham ilova ishlayveradi.
    }
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final o = err.requestOptions;
    final code = err.response?.statusCode ?? 0;
    final offline =
        err.type != DioExceptionType.cancel &&
        (err.response == null || code >= 500);
    if (offline && _cacheable(o)) {
      try {
        final saved = await _db().getMeta(_key(o));
        if (saved != null) {
          return handler.resolve(
            Response<dynamic>(
              requestOptions: o,
              data: jsonDecode(saved),
              statusCode: 200,
              extra: {fromCache: true},
            ),
          );
        }
      } on Object {
        // Saqlangan javob o'qilmasa asl xato qaytadi.
      }
    }
    handler.next(err);
  }
}
