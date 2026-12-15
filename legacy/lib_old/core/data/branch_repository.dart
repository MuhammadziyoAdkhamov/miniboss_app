import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_exception.dart';
import '../network/api_mode.dart';
import '../network/dio_provider.dart';
import '../widgets/ui.dart';

/// Filial. Serverda: /filiallar. Filialga biriktirilgan xodim (filial_id bor)
/// faqat o'z filialini ko'radi — buni server o'zi ajratadi; filial_id null
/// bo'lsa xodim hamma filialda ishlaydi.
class Branch {
  const Branch(this.id, this.name);
  final int id;

  /// Demo rejimda bo'sh — "1-filial" deb ko'rsatiladi.
  final String name;
}

final branchesProvider = FutureProvider<List<Branch>>((ref) async {
  if (!ref.watch(apiModeProvider)) return const [Branch(1, ''), Branch(2, '')];
  return apiCall(
    () async => [
      for (final j in asRows(
        (await ref.read(dioProvider).get('/filiallar')).data,
      ))
        if (j['faol'] != false)
          Branch(asInt(j['id']) ?? 0, j['nomi']?.toString() ?? ''),
    ],
  );
});

/// Bos yangi filial qo'shadi (POST /filiallar).
Future<Branch> addBranch(WidgetRef ref, String name) async {
  final j = await apiCall(
    () async =>
        (await ref.read(dioProvider).post('/filiallar', data: {'nomi': name}))
            .data,
  );
  ref.invalidate(branchesProvider);
  final m = j is Map ? j : const {};
  return Branch(asInt(m['id']) ?? 0, m['nomi']?.toString() ?? name);
}

/// Filial nomi: serverdagi nomi yoki "1-filial".
String branchName(BuildContext context, int id, [List<Branch>? all]) {
  final name = all?.where((b) => b.id == id).firstOrNull?.name ?? '';
  return name.trim().isEmpty ? context.l10n.branchN(id) : context.tr(name);
}
