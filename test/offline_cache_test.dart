import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/network/offline_cache_interceptor.dart';
import 'package:miniboss/data/local/database.dart';

/// Birinchi so'rovga javob beradi, keyin "internet yo'q" bo'ladi.
class _FlakyAdapter implements HttpClientAdapter {
  bool online = true;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (!online) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode([
        {'id': 1, 'nomi': 'Бичув'},
      ]),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  test('internet yo\'q paytda oxirgi saqlangan GET javobi qaytadi', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final adapter = _FlakyAdapter();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(OfflineCacheInterceptor(() => db));

    final first = await dio.get<dynamic>('/bolimlar');
    expect((first.data as List).single['nomi'], 'Бичув');
    // Yozish fonda bajariladi — tugashini kutamiz.
    await Future<void>.delayed(const Duration(milliseconds: 50));

    adapter.online = false;
    final cached = await dio.get<dynamic>('/bolimlar');
    expect((cached.data as List).single['id'], 1);
    expect(cached.extra[OfflineCacheInterceptor.fromCache], isTrue);

    // Saqlanmagan manzil uchun asl xato qaytadi.
    await expectLater(
      dio.get<dynamic>('/boshqa'),
      throwsA(isA<DioException>()),
    );

    // Chiqishda hammasi o'chadi.
    await db.wipe();
    await expectLater(
      dio.get<dynamic>('/bolimlar'),
      throwsA(isA<DioException>()),
    );
  });
}
