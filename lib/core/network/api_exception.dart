import 'package:dio/dio.dart';

class ApiException implements Exception {
  const ApiException({
    required this.status,
    this.detail,
    this.errorId,
    this.retryAfter,
  });

  /// 0 — tarmoq xatosi (internet yo'q / timeout).
  final int status;
  final String? detail;
  final String? errorId;
  final int? retryAfter;

  bool get isNetwork => status == 0;

  /// Foydalanuvchiga `detail`ning o'zini ko'rsatish mumkin bo'lgan holatlar.
  bool get showsDetail =>
      const {400, 403, 409, 423}.contains(status) && detail != null;

  factory ApiException.from(DioException e) {
    final r = e.response;
    if (r == null) return const ApiException(status: 0);
    final data = r.data;
    String? detail;
    String? errorId;
    if (data is Map) {
      final d = data['detail'];
      detail = d is String ? d : null;
      errorId = data['xato_id']?.toString();
    }
    return ApiException(
      status: r.statusCode ?? 0,
      detail: detail,
      errorId: errorId,
      retryAfter: int.tryParse(r.headers.value('retry-after') ?? ''),
    );
  }

  @override
  String toString() => 'ApiException($status, $detail)';
}

Future<T> apiCall<T>(Future<T> Function() f) async {
  try {
    return await f();
  } on DioException catch (e) {
    throw ApiException.from(e);
  }
}
