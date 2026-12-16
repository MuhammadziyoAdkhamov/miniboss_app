import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/dio_client.dart';
import 'user.dart';

/// `/auth/*`, `/me`, `/filials`.
class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<Tokens> login({
    required String phone,
    required String password,
  }) async {
    final json = await _api.post<Map<String, dynamic>>(
      '/auth/login',
      data: {'phone': phone.trim(), 'password': password},
    );
    return Tokens.fromJson(json);
  }

  Future<void> logout(String refresh) =>
      _api.post<dynamic>('/auth/logout', data: {'refresh': refresh});

  Future<User> me() async =>
      User.fromJson(await _api.get<Map<String, dynamic>>('/me'));

  /// Boshqa qurilmalardagi sessiyalar bekor bo'ladi; javobda yangi tokenlar.
  Future<Tokens> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final json = await _api.post<Map<String, dynamic>>(
      '/me/password',
      data: {'old_password': oldPassword, 'new_password': newPassword},
    );
    return Tokens.fromJson(json);
  }

  Future<List<Filial>> filials() async {
    final list = await _api.get<List<dynamic>>('/filials');
    return [for (final e in list) Filial.fromJson(e as Map<String, dynamic>)];
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(apiClientProvider)),
);
