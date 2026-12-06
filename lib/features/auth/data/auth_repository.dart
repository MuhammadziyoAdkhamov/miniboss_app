import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/user.dart';

class AuthRepository {
  AuthRepository(this._dio);
  final Dio _dio;

  Future<({String access, String refresh})> login(
    String phone,
    String password,
  ) => apiCall(() async {
    final r = await _dio.post(
      '/auth/kirish',
      data: {'telefon': phone, 'parol': password, 'qurilma': _deviceName()},
    );
    return (
      access: r.data['access_token'] as String,
      refresh: r.data['refresh_token'] as String,
    );
  });

  Future<AuthUser> me() => apiCall(() async {
    final j = (await _dio.get('/auth/men')).data as Map<String, dynamic>;
    if (!Role.isSupported(j['rol']?.toString() ?? '')) {
      throw const ApiException(
        status: 403,
        detail: 'Бу рол учун иловада бўлим йўқ',
      );
    }
    return AuthUser.fromJson(j);
  });

  Future<AuthUser> updateProfile(Map<String, dynamic> data) => apiCall(
    () async => AuthUser.fromJson(
      (await _dio.put('/auth/men', data: data)).data as Map<String, dynamic>,
    ),
  );

  Future<void> changePassword(String oldPass, String newPass) => apiCall(
    () => _dio.put(
      '/auth/men/parol',
      data: {'eski_parol': oldPass, 'yangi_parol': newPass},
    ),
  );

  Future<void> logout() => apiCall(() => _dio.post('/auth/chiqish'));

  Future<List<Map<String, dynamic>>> sessions() => apiCall(
    () async => ((await _dio.get('/auth/men/sessiyalar')).data as List)
        .cast<Map<String, dynamic>>(),
  );

  static String _deviceName() {
    final os = kIsWeb ? 'web' : defaultTargetPlatform.name;
    return 'Flutter · $os';
  }
}

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(ref.watch(dioProvider)),
);
