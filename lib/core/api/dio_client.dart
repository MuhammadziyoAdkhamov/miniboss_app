import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api_config.dart';
import 'api_error.dart';
import 'auth_interceptor.dart';
import 'idempotency.dart';
import 'network_status.dart';
import 'token_storage.dart';

/// Sessiya tugaganda (refresh yiqilganda) chaqiriladi.
/// `sessionProvider` buni o'zi o'rnatadi; shu orqali core qatlami auth'ni
/// to'g'ridan-to'g'ri import qilmaydi.
class SessionExpiredHook {
  void Function() handler = _noop;

  static void _noop() {}
}

final sessionExpiredHookProvider = Provider<SessionExpiredHook>(
  (ref) => SessionExpiredHook(),
);

BaseOptions _baseOptions() => BaseOptions(
  baseUrl: kApiUrl,
  connectTimeout: kConnectTimeout,
  receiveTimeout: kReceiveTimeout,
  contentType: Headers.jsonContentType,
  responseType: ResponseType.json,
);

/// Internet holatini belgilaydi va xatoni [ApiFailure] ga o'giradi.
class _ErrorInterceptor extends Interceptor {
  _ErrorInterceptor(this.ref);

  final Ref ref;

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler h) {
    ref.read(networkStatusProvider.notifier).markOnline();
    h.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final failure = ApiFailure.fromDio(err);
    final notifier = ref.read(networkStatusProvider.notifier);
    if (failure.isNetwork) {
      notifier.markOffline();
    } else if (err.response != null) {
      notifier.markOnline();
    }
    handler.next(err.copyWith(error: failure));
  }
}

final dioProvider = Provider<Dio>((ref) {
  final tokens = ref.watch(tokenStorageProvider);
  final refreshDio = Dio(_baseOptions());
  final dio = Dio(_baseOptions());
  dio.interceptors.addAll([
    AuthInterceptor(
      dio: dio,
      refreshDio: refreshDio,
      tokens: tokens,
      onSessionExpired: () => ref.read(sessionExpiredHookProvider).handler(),
    ),
    IdempotencyInterceptor(),
    _ErrorInterceptor(ref),
  ]);
  ref.onDispose(() {
    dio.close();
    refreshDio.close();
  });
  return dio;
});

/// Repository'lar uchun yupqa qobiq: javob `data` sini qaytaradi,
/// har qanday xatoni [ApiFailure] qilib tashlaydi.
class ApiClient {
  ApiClient(this.dio);

  final Dio dio;

  Future<T> get<T>(String path, {Map<String, dynamic>? query}) =>
      _run(() => dio.get<T>(path, queryParameters: _clean(query)));

  /// [idempotencyKey] forma tomonidan beriladi (`SaveKey`).
  Future<T> post<T>(String path, {Object? data, String? idempotencyKey}) =>
      _run(
        () => dio.post<T>(
          path,
          data: data,
          options: idempotencyKey == null ? null : idempotent(idempotencyKey),
        ),
      );

  Future<T> patch<T>(String path, {Object? data}) =>
      _run(() => dio.patch<T>(path, data: data));

  Future<T> put<T>(String path, {Object? data}) =>
      _run(() => dio.put<T>(path, data: data));

  Future<T> delete<T>(String path) => _run(() => dio.delete<T>(path));

  static Map<String, dynamic>? _clean(Map<String, dynamic>? q) {
    if (q == null) return null;
    return {
      for (final e in q.entries)
        if (e.value != null && e.value != '') e.key: e.value,
    };
  }

  static Future<T> _run<T>(Future<Response<T>> Function() call) async {
    try {
      final res = await call();
      return res.data as T;
    } on DioException catch (e) {
      throw ApiFailure.fromDio(e);
    }
  }
}

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(ref.watch(dioProvider)),
);
