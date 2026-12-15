import 'dart:async';

import 'package:dio/dio.dart';

import 'token_storage.dart';

/// `Authorization: Bearer` qo'shadi va 401 da tokenni yangilaydi.
///
/// Bir vaqtda bir nechta so'rov 401 olsa, `/auth/refresh` faqat bir marta
/// chaqiriladi (umumiy [Completer]), qolganlar natijani kutadi va yangi
/// token bilan qayta yuboriladi. Refresh yiqilsa — tokenlar o'chiriladi
/// va [onSessionExpired] chaqiriladi (router login ekraniga o'tadi).
///
/// Oddiy [Interceptor] ishlatiladi (navbatli emas): qayta yuborilgan so'rov
/// yana 401 olsa, navbat o'zini o'zi kutib qolmasligi uchun.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required this.dio,
    required this.refreshDio,
    required this.tokens,
    required this.onSessionExpired,
  });

  /// Asosiy klient: so'rovni qayta yuborish uchun.
  final Dio dio;

  /// Interceptorsiz klient: faqat `/auth/refresh` uchun.
  final Dio refreshDio;
  final TokenStorage tokens;
  final void Function() onSessionExpired;

  static const _retriedFlag = 'auth_retried';
  Completer<String?>? _refreshing;

  static bool _isAuthPath(String path) =>
      path.startsWith('/auth/login') ||
      path.startsWith('/auth/refresh') ||
      path.startsWith('/auth/logout');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final access = tokens.access;
    if (access != null && !_isAuthPath(options.path)) {
      options.headers['Authorization'] = 'Bearer $access';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final request = err.requestOptions;
    if (err.response?.statusCode != 401 ||
        _isAuthPath(request.path) ||
        request.extra[_retriedFlag] == true) {
      return handler.next(err);
    }

    final usedToken = request.headers['Authorization'];
    final current = tokens.access;
    String? fresh;
    if (current != null && usedToken != 'Bearer $current') {
      // Boshqa so'rov tokenni allaqachon yangilagan.
      fresh = current;
    } else {
      fresh = await _refresh();
    }

    if (fresh == null) {
      return handler.next(err);
    }
    request.headers['Authorization'] = 'Bearer $fresh';
    request.extra[_retriedFlag] = true;
    try {
      final response = await dio.fetch<dynamic>(request);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  Future<String?> _refresh() {
    final running = _refreshing;
    if (running != null) return running.future;
    final completer = Completer<String?>();
    _refreshing = completer;
    unawaited(_doRefresh(completer));
    return completer.future;
  }

  Future<void> _doRefresh(Completer<String?> completer) async {
    try {
      final refresh = tokens.refresh;
      if (refresh == null) {
        await _expire();
        completer.complete(null);
        return;
      }
      final res = await refreshDio.post<Map<String, dynamic>>(
        '/auth/refresh',
        data: {'refresh': refresh},
      );
      final data = res.data!;
      final access = data['access'] as String;
      await tokens.save(access: access, refresh: data['refresh'] as String);
      completer.complete(access);
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if (status != null && status >= 400 && status < 500) {
        // Refresh token yaroqsiz — sessiya tugadi.
        await _expire();
      }
      completer.complete(null);
    } catch (_) {
      await _expire();
      completer.complete(null);
    } finally {
      _refreshing = null;
    }
  }

  Future<void> _expire() async {
    await tokens.clear();
    onSessionExpired();
  }
}
