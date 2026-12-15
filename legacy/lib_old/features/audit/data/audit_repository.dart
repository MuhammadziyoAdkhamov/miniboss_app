import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../domain/audit_models.dart';

/// Bir so'rovda olinadigan yozuvlar soni.
const auditPageSize = 50;

abstract class AuditRepository {
  /// Yangilari birinchi; [olderThan] berilsa — shu id'dan eskilari.
  Future<List<AuditEntry>> page({int? olderThan});
}

/// Namoyish rejimida jurnal yuritilmaydi.
class DemoAuditRepository implements AuditRepository {
  const DemoAuditRepository();

  @override
  Future<List<AuditEntry>> page({int? olderThan}) async => const [];
}

class ApiAuditRepository implements AuditRepository {
  ApiAuditRepository(this._ref);
  final Ref _ref;

  @override
  Future<List<AuditEntry>> page({int? olderThan}) => apiCall(() async {
    final r = await _ref
        .read(dioProvider)
        .get(
          '/audit-jurnali',
          queryParameters: {'limit': auditPageSize, 'oldingi_id': ?olderThan},
        );
    return [for (final j in asRows(r.data)) AuditEntry.fromJson(j)];
  });
}

final auditRepositoryProvider = Provider<AuditRepository>(
  (ref) => ref.watch(apiModeProvider)
      ? ApiAuditRepository(ref)
      : const DemoAuditRepository(),
);

class AuditLogNotifier extends AsyncNotifier<AuditPage> {
  @override
  Future<AuditPage> build() async =>
      _page(const [], await ref.watch(auditRepositoryProvider).page());

  AuditPage _page(List<AuditEntry> loaded, List<AuditEntry> rows) =>
      AuditPage([...loaded, ...rows], hasMore: rows.length >= auditPageSize);

  /// Eskiroq yozuvlarni oxiriga qo'shadi (xato bo'lsa chaqiruvchiga otiladi).
  Future<void> loadMore() async {
    final cur = state.value;
    if (cur == null || !cur.hasMore || cur.items.isEmpty) return;
    final rows = await ref
        .read(auditRepositoryProvider)
        .page(olderThan: cur.items.last.id);
    // Orada yangilangan bo'lsa (tortib yangilash) eski natija tashlanadi.
    if (!ref.mounted || !identical(state.value, cur)) return;
    state = AsyncData(_page(cur.items, rows));
  }
}

final auditLogProvider =
    AsyncNotifierProvider.autoDispose<AuditLogNotifier, AuditPage>(
      AuditLogNotifier.new,
    );
