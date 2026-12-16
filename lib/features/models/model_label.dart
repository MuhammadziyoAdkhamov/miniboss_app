import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/permissions.dart';
import '../../core/auth/session.dart';
import '../../data/repositories.dart';

/// Model id → rangi. Nofaol modellar ham: eski yozuvlarda uchraydi.
final _modelColorsProvider = FutureProvider.autoDispose<Map<int, String>>((
  ref,
) async {
  final role = ref.watch(currentUserProvider)?.role;
  // Sotuvchiga server modellar ro'yxatini bermaydi.
  if (role == null || !canAccess(role, AppSection.models)) return const {};
  final repo = ref.watch(modelsRepositoryProvider);
  final pages = await Future.wait([
    for (final active in [true, false])
      repo.list({'is_active': active, 'limit': 500}),
  ]);
  return {
    for (final p in pages)
      for (final m in p.items)
        if ((m.color ?? '').trim().isNotEmpty) m.id: m.color!.trim(),
  };
});

/// Model nomi hamma joyda bir xil: "1103, ko'k". Rangi yo'q bo'lsa faqat nomi.
final modelLabelProvider =
    Provider.autoDispose<String Function(int? id, String name)>((ref) {
      final colors = ref.watch(_modelColorsProvider).value ?? const {};
      return (id, name) {
        final c = colors[id];
        return c == null ? name : '$name, $c';
      };
    });
