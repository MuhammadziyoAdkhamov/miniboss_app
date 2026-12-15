import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/auth_controller.dart';

/// Haqiqiy login bilan kirilgan bo'lsa — ma'lumot serverdan, aks holda demo.
final apiModeProvider = Provider<bool>(
  (ref) => switch (ref.watch(authProvider)) {
    AuthLoggedIn(:final demo) => !demo,
    _ => false,
  },
);

int? asInt(Object? v) => v is int ? v : int.tryParse(v?.toString() ?? '');

List<Map<String, dynamic>> asRows(Object? data) =>
    (data as List? ?? const []).cast<Map<String, dynamic>>();
