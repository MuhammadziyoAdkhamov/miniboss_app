import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';

/// Server: `/foydalanuvchilar/{id}/bolimlar` — xodim qaysi bo'limlarni ko'radi va yozadi.
class PermissionsRepository {
  PermissionsRepository(this._ref);
  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<List<int>> departments(int userId) => apiCall(() async {
    final r = await _dio.get('/foydalanuvchilar/$userId/bolimlar');
    return [for (final v in (r.data as List)) ?asInt(v)];
  });

  Future<void> setDepartments(int userId, List<int> ids) => apiCall(
    () => _dio.put(
      '/foydalanuvchilar/$userId/bolimlar',
      data: {'bolim_idlar': ids},
    ),
  );
}

final permissionsRepositoryProvider = Provider(
  (ref) => PermissionsRepository(ref),
);

final staffDepartmentsProvider = FutureProvider.autoDispose
    .family<List<int>, int>((ref, id) {
      if (!ref.watch(apiModeProvider)) return const <int>[];
      return ref.watch(permissionsRepositoryProvider).departments(id);
    });
