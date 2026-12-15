import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';

/// `Options.extra` dagi kalit: forma yaratgan Idempotency-Key.
const String kIdempotencyExtra = 'idempotency_key';

const _uuid = Uuid();

/// Yangi idempotency kaliti (UUID v4).
String newIdempotencyKey() => _uuid.v4();

/// Forma kalitini so'rovga biriktiradigan [Options].
Options idempotent(String key, [Options? base]) {
  final options = base ?? Options();
  return options.copyWith(
    extra: {...?options.extra, kIdempotencyExtra: key},
  );
}

/// Barcha POST so'rovlarga (`/auth/*` dan tashqari) `Idempotency-Key`
/// sarlavhasini qo'shadi. Kalit formadan kelsa o'sha ishlatiladi —
/// tarmoq xatosidan keyin qayta urinishda server yozuvni ikki marta
/// yaratmaydi.
class IdempotencyInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.method.toUpperCase() == 'POST' &&
        !options.path.startsWith('/auth/') &&
        !options.headers.containsKey('Idempotency-Key')) {
      final key = options.extra[kIdempotencyExtra] as String?;
      options.headers['Idempotency-Key'] = key ?? newIdempotencyKey();
    }
    handler.next(options);
  }
}

/// Forma "Saqlash" amali uchun kalit boshqaruvchisi.
///
/// Kalit birinchi bosishda yaratiladi. Tarmoq xatosida saqlanib qoladi
/// (qayta urinish o'sha kalit bilan ketadi), muvaffaqiyat yoki server
/// rad etganda tozalanadi.
class SaveKey {
  String? _key;

  String get current => _key ??= newIdempotencyKey();

  void onSuccess() => _key = null;

  void onServerRejected() => _key = null;
}
