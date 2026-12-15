import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/database_provider.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../storage/settings.dart';
import 'auth_interceptor.dart';
import 'offline_cache_interceptor.dart';

class _Counter extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

/// Refresh muvaffaqiyatsiz bo'lsa (sessiya yopilgan) oshiriladi; AuthController tinglaydi.
final sessionExpiredProvider = NotifierProvider<_Counter, int>(_Counter.new);

final dioProvider = Provider<Dio>((ref) {
  final base = ref.watch(settingsProvider.select((s) => s.baseUrl));
  final dio = Dio(
    BaseOptions(
      baseUrl: base,
      connectTimeout: const Duration(seconds: 10),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Accept': 'application/json'},
    ),
  );
  dio.interceptors.add(
    AuthInterceptor(
      dio,
      ref.read(tokenStorageProvider),
      () => ref.read(sessionExpiredProvider.notifier).bump(),
    ),
  );
  // Internet bo'lmasa oxirgi saqlangan ma'lumot ko'rsatiladi.
  dio.interceptors.add(
    OfflineCacheInterceptor(
      () => ref.read(databaseProvider),
      // So'rov paytida o'qiladi (qurilish paytida emas): aylanma bog'liqlik yo'q.
      userId: () => switch (ref.read(authProvider)) {
        AuthLoggedIn(:final user) => user.id,
        _ => null,
      },
    ),
  );
  return dio;
});
