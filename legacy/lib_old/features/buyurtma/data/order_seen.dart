import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/settings.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/order_models.dart';
import 'order_repository.dart';

String _key(int userId) => 'seen_orders_$userId';

/// Boshqaruvchi ko'rib chiqqan buyurtmalar (shu telefonda, har foydalanuvchiga alohida).
class SeenOrdersNotifier extends Notifier<Set<int>> {
  @override
  Set<int> build() {
    final auth = ref.watch(authProvider);
    if (auth is! AuthLoggedIn) return const {};
    try {
      final list =
          ref.read(sharedPrefsProvider).getStringList(_key(auth.user.id)) ??
          const <String>[];
      return {for (final s in list) ?int.tryParse(s)};
    } catch (_) {
      return const {};
    }
  }

  Future<void> markSeen(Iterable<int> ids) async {
    final auth = ref.read(authProvider);
    if (auth is! AuthLoggedIn) return;
    final next = {...state, ...ids};
    if (next.length == state.length) return;
    state = next;
    await ref.read(sharedPrefsProvider).setStringList(_key(auth.user.id), [
      for (final i in next) '$i',
    ]);
  }
}

final seenOrdersProvider = NotifierProvider<SeenOrdersNotifier, Set<int>>(
  SeenOrdersNotifier.new,
);

/// Yangi (ko'rilmagan) faol buyurtmalar soni: Zakazlar yorlig'idagi qizil raqam.
final unseenOrdersCountProvider = Provider<int>((ref) {
  final auth = ref.watch(authProvider);
  if (auth is! AuthLoggedIn || auth.user.role != Role.boshqaruvchi) return 0;
  final seen = ref.watch(seenOrdersProvider);
  final orders = ref.watch(ordersProvider).value ?? const <Order>[];
  return orders
      .where(
        (o) =>
            (o.status == OrderStatus.yangi ||
                o.status == OrderStatus.jarayonda) &&
            !seen.contains(o.id),
      )
      .length;
});
