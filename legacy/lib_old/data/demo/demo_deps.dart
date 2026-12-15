import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'demo_store.dart';

typedef DemoDeps = ({DemoStore store, void Function() notify});

/// Demo repozitoriylar uchun: ma'lumot ombori + "o'zgardi" signali.
/// Provayderda `ref.watch(demoVersionProvider)` bo'lgani uchun, o'zgarishdan keyin hamma ekran yangilanadi.
DemoDeps demoDeps(Ref ref) {
  ref.watch(demoVersionProvider);
  return (
    store: ref.read(demoStoreProvider),
    notify: () => ref.read(demoVersionProvider.notifier).bump(),
  );
}
