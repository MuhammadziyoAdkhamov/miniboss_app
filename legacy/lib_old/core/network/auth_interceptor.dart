import 'package:dio/dio.dart';

import '../storage/token_storage.dart';

/// 401 bo'lsa tokenni BIR MARTA yangilaydi. QueuedInterceptor so'rovlarni navbatga qo'yadi:
/// bir vaqtda faqat bitta yangilash ketadi.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this.dio, this.storage, this.onLoggedOut);

  final Dio dio;
  final TokenStorage storage;
  final void Function() onLoggedOut;

  /// Vaqt chegarasiz bo'lsa, osilgan yangilash so'rovi QueuedInterceptor orqali
  /// ilovadagi hamma so'rovni to'xtatib qo'yadi.
  late final Dio _plain = Dio(
    BaseOptions(
      baseUrl: dio.options.baseUrl,
      connectTimeout: const Duration(seconds: 8),
      sendTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final t = await storage.access();
    if (t != null) options.headers['Authorization'] = 'Bearer $t';
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final e = err;
    final h = handler;
    final o = e.requestOptions;
    if (e.response?.statusCode != 401 ||
        o.path.startsWith('/auth/') ||
        o.extra['retried'] == true) {
      return h.next(e);
    }
    final sent = o.headers['Authorization'];
    // Token umuman yo'q (yoki yangilash tokeni yo'q): yangilab bo'lmaydi, hamma
    // so'rov jim 401 bilan qaytadi va hech narsa saqlanmaydi — qayta kirish kerak.
    if (await storage.access() == null || await storage.refresh() == null) {
      await storage.clearTokens();
      onLoggedOut();
      return h.next(e);
    }
    if (sent == 'Bearer ${await storage.access()}') {
      try {
        final r = await _plain.post(
          '/auth/yangilash',
          data: {'refresh_token': await storage.refresh()},
        );
        await storage.write(
          r.data['access_token'] as String,
          r.data['refresh_token'] as String,
        );
      } on DioException catch (x) {
        final code = x.response?.statusCode;
        if (code == 401 || code == 403 || code == 422) {
          await storage.clearTokens();
          onLoggedOut();
        }
        return h.next(e);
      }
    }
    o.extra['retried'] = true;
    o.headers['Authorization'] = 'Bearer ${await storage.access()}';
    try {
      h.resolve(await dio.fetch(o));
    } on DioException catch (x) {
      h.next(x);
    }
  }
}
