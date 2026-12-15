import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/api_error.dart';
import '../api/dio_client.dart';
import '../api/token_storage.dart';
import 'auth_repository.dart';
import 'user.dart';

/// Joriy sessiya: `null` — kirilmagan.
///
/// Ilova ochilganda saqlangan token bilan `GET /me` chaqiriladi
/// (avtomatik kirish). Internet yo'q bo'lsa holat xato bo'ladi va
/// splash ekranida "Qayta urinish" chiqadi.
class SessionNotifier extends AsyncNotifier<User?> {
  @override
  Future<User?> build() async {
    // Refresh yiqilsa interceptor shu yerga xabar beradi.
    ref.read(sessionExpiredHookProvider).handler = _onExpired;

    final tokens = ref.read(tokenStorageProvider);
    await tokens.load();
    if (tokens.access == null) return null;
    try {
      return await ref.read(authRepositoryProvider).me();
    } on ApiFailure catch (e) {
      if (e.kind == FailureKind.unauthorized) {
        await tokens.clear();
        return null;
      }
      rethrow;
    }
  }

  void _onExpired() {
    if (state.value != null) state = const AsyncData(null);
  }

  /// Kirish. Xato bo'lsa [ApiFailure] tashlanadi, holat o'zgarmaydi.
  Future<void> login({required String phone, required String password}) async {
    final result = await ref
        .read(authRepositoryProvider)
        .login(phone: phone, password: password);
    await ref
        .read(tokenStorageProvider)
        .save(access: result.access, refresh: result.refresh);
    state = AsyncData(result.user);
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final result = await ref
        .read(authRepositoryProvider)
        .changePassword(oldPassword: oldPassword, newPassword: newPassword);
    await ref
        .read(tokenStorageProvider)
        .save(access: result.access, refresh: result.refresh);
    state = AsyncData(result.user);
  }

  /// Chiqish: serverda refresh bekor qilinadi (xato bo'lsa ham lokal chiqiladi).
  Future<void> logout() async {
    final tokens = ref.read(tokenStorageProvider);
    final refresh = tokens.refresh;
    if (refresh != null) {
      try {
        await ref
            .read(authRepositoryProvider)
            .logout(refresh)
            .timeout(const Duration(seconds: 5));
      } catch (_) {
        // Server javob bermasa ham foydalanuvchi chiqadi.
      }
    }
    await tokens.clear();
    state = const AsyncData(null);
  }

  /// Splash ekranidagi "Qayta urinish".
  void retry() => ref.invalidateSelf();
}

final sessionProvider = AsyncNotifierProvider<SessionNotifier, User?>(
  SessionNotifier.new,
);

/// Kirgan foydalanuvchi (faqat kirilgan ekranlarda ishlatiladi).
final currentUserProvider = Provider<User?>(
  (ref) => ref.watch(sessionProvider).value,
);
