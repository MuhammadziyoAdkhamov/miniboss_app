import 'package:dio/dio.dart';

/// Server xatosining turi. Matnni UI qatlami `failureText` orqali tanlaydi.
enum FailureKind {
  /// Internet yo'q yoki server javob bermadi.
  network,

  /// 401 — token yaroqsiz yoki login/parol noto'g'ri.
  unauthorized,

  /// 403 — ruxsat yo'q.
  forbidden,

  /// 404.
  notFound,

  /// 409 — biznes qoida buzildi (masalan, qoldiq yetmaydi).
  conflict,

  /// 422 — maydon tekshiruvi.
  validation,

  /// 429 — juda ko'p urinish.
  rateLimited,

  /// 5xx.
  server,

  /// Boshqa holatlar.
  unknown,
}

/// Server `{ "error": { "code", "message", "details" } }` javobidan
/// yoki tarmoq xatosidan olingan yagona xato turi.
class ApiFailure implements Exception {
  const ApiFailure({
    required this.kind,
    this.statusCode,
    this.code,
    this.message,
    this.fieldErrors = const {},
    this.blockers = const [],
  });

  final FailureKind kind;
  final int? statusCode;

  /// Server xato kodi, masalan `INSUFFICIENT_STOCK`.
  final String? code;

  /// Serverning foydalanuvchiga mo'ljallangan matni.
  final String? message;

  /// Maydon nomi → xato matni (422/409 dagi `details`).
  final Map<String, String> fieldErrors;

  /// 409: o'zgarishga to'sib turgan yozuvlar (`details.blockers`).
  final List<Map<String, dynamic>> blockers;

  bool get isNetwork => kind == FailureKind.network;

  /// 422 va 409 xatolar forma maydoni ostida ko'rsatiladi.
  bool get isFieldLevel =>
      kind == FailureKind.validation || kind == FailureKind.conflict;

  @override
  String toString() => 'ApiFailure($kind, $statusCode, $code, $message)';

  /// Istalgan xatoni [ApiFailure] ga aylantiradi.
  static ApiFailure from(Object error) {
    if (error is ApiFailure) return error;
    if (error is DioException) return fromDio(error);
    return const ApiFailure(kind: FailureKind.unknown);
  }

  static ApiFailure fromDio(DioException e) {
    final inner = e.error;
    if (inner is ApiFailure) return inner;
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const ApiFailure(kind: FailureKind.network);
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        if (e.response == null) {
          return const ApiFailure(kind: FailureKind.network);
        }
      case DioExceptionType.badResponse:
        break;
    }
    final response = e.response;
    final status = response?.statusCode;
    String? code;
    String? message;
    final fields = <String, String>{};
    final blockers = <Map<String, dynamic>>[];
    final data = response?.data;
    if (data is Map && data['error'] is Map) {
      final err = data['error'] as Map;
      code = err['code'] as String?;
      message = err['message'] as String?;
      final details = err['details'];
      if (details is Map) {
        final list = details['fields'];
        if (list is List) {
          for (final f in list) {
            if (f is Map && f['field'] is String) {
              fields[f['field'] as String] = (f['message'] as String?) ?? '';
            }
          }
        }
        for (final b in (details['blockers'] as List?) ?? const []) {
          if (b is Map) blockers.add(b.cast<String, dynamic>());
        }
        final single = details['field'];
        if (single is String && message != null) {
          fields.putIfAbsent(single, () => message!);
        }
      }
    }
    return ApiFailure(
      kind: _kindFor(status),
      statusCode: status,
      code: code,
      message: message,
      fieldErrors: fields,
      blockers: blockers,
    );
  }

  static FailureKind _kindFor(int? status) {
    if (status == null) return FailureKind.unknown;
    if (status == 401) return FailureKind.unauthorized;
    if (status == 403) return FailureKind.forbidden;
    if (status == 404) return FailureKind.notFound;
    if (status == 409) return FailureKind.conflict;
    if (status == 422 || status == 400) return FailureKind.validation;
    if (status == 429) return FailureKind.rateLimited;
    if (status >= 500) return FailureKind.server;
    return FailureKind.unknown;
  }
}
