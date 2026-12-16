import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/dio_client.dart';
import '../../../core/auth/permissions.dart';
import '../../../core/domain/stage.dart';
import '../../../core/format/date.dart';
import '../../batches/domain/batch.dart';
import '../../payroll/data/payroll_providers.dart';
import '../domain/production.dart';

final productionRepositoryProvider = Provider<ProductionRepository>(
  (ref) => ProductionRepository(ref.watch(apiClientProvider)),
);

/// Hodim orqali ishlab chiqarish: ish berish → jarayonga → bajarildi.
class ProductionRepository {
  ProductionRepository(this.api);

  final ApiClient api;

  List<Map<String, dynamic>> _list(Object? v) => [
    for (final e in (v as List?) ?? const []) e as Map<String, dynamic>,
  ];

  Future<List<StageSummary>> stages({int? filialId, DateTime? date}) async =>
      _list(
        await api.get<List<dynamic>>(
          '/production/stages',
          query: {
            'filial_id': filialId,
            if (date != null) 'date': apiDate(date),
          },
        ),
      ).map(StageSummary.fromJson).toList();

  Future<List<WorkerRow>> workers(Stage stage, {int? filialId}) async => _list(
    await api.get<List<dynamic>>(
      '/production/stages/${stage.api}/workers',
      query: {'filial_id': filialId, 'date': apiDate(today())},
    ),
  ).map(WorkerRow.fromJson).toList();

  Future<List<ModelQty>> waiting(Stage stage, {int? filialId}) async => _list(
    await api.get<List<dynamic>>(
      '/production/stages/${stage.api}/waiting',
      query: {'filial_id': filialId},
    ),
  ).map(ModelQty.fromJson).toList();

  Future<void> give({
    required Stage stage,
    required int workerId,
    required int modelId,
    required int qty,
    required DateTime date,
    required String key,
  }) => api.post<dynamic>(
    '/production/give',
    data: {
      'stage': stage.api,
      'worker_id': workerId,
      'model_id': modelId,
      'qty': qty,
      'date': apiDate(date),
    },
    idempotencyKey: key,
  );

  Future<void> start({
    required Stage stage,
    required int workerId,
    int? modelId,
    int? qty,
    int? batchId,
    required DateTime date,
    required String key,
  }) => api.post<dynamic>(
    '/production/start',
    data: {
      'stage': stage.api,
      'worker_id': workerId,
      'model_id': ?modelId,
      'qty': ?qty,
      'batch_id': ?batchId,
      'date': apiDate(date),
    },
    idempotencyKey: key,
  );

  Future<void> done({
    required Stage stage,
    required int workerId,
    required int modelId,
    required int qty,
    required DateTime date,
    Stage? next,
    required String key,
  }) => api.post<dynamic>(
    '/production/done',
    data: {
      'stage': stage.api,
      'worker_id': workerId,
      'model_id': modelId,
      'qty': qty,
      'date': apiDate(date),
      'next_stage': next?.api,
    },
    idempotencyKey: key,
  );

  /// Hodimdagi qaytarib olsa bo'ladigan yozuvlar (ochiq bichuvlar ichidan).
  Future<List<WorkTake>> undoable({
    required Stage stage,
    required int workerId,
    required Set<int> modelIds,
    int? filialId,
  }) async {
    final page = await api.get<Map<String, dynamic>>(
      '/batches',
      query: {'status': 'open', 'filial_id': filialId, 'limit': 500},
    );
    final ids = [
      for (final b in _list(page['items']))
        if (modelIds.contains(b['model_id'])) b['id'] as int,
    ];
    final out = <WorkTake>[];
    for (var i = 0; i < ids.length; i += 8) {
      final chunk = await Future.wait([
        for (final id in ids.skip(i).take(8))
          api.get<Map<String, dynamic>>('/batches/$id'),
      ]);
      for (final b in chunk) {
        out.addAll(undoableTakes(b, stage: stage.api, workerId: workerId));
      }
    }
    return out..sort((a, b) => b.id.compareTo(a.id));
  }

  /// `GET /stage-works`: hamma sahifalar (bittada 500 tadan).
  Future<List<Map<String, dynamic>>> _works(Map<String, dynamic> q) async {
    final out = <Map<String, dynamic>>[];
    for (var page = 1; ; page++) {
      final json = await api.get<Map<String, dynamic>>(
        '/stage-works',
        query: {...q, 'page': page, 'limit': 500},
      );
      final items = _list(json['items']);
      out.addAll(items);
      final total = (json['total'] as num?)?.toInt() ?? 0;
      if (items.isEmpty || out.length >= total) return out;
    }
  }

  /// Hodimning [from]–[to] kunlarida bajargan ishlari, yangisi birinchi.
  Future<List<WorkerWork>> workerWorks(
    int workerId, {
    required DateTime from,
    required DateTime to,
  }) async {
    final works = await _works({
      'worker_id': workerId,
      'from': apiDate(from),
      'to': apiDate(to),
    });
    // Ish yozuvida model nomi yo'q: u bichuvdan olinadi.
    final ids = {for (final w in works) w['batch_id'] as int}.toList();
    final batches = <int, Map<String, dynamic>>{};
    for (var i = 0; i < ids.length; i += 8) {
      final chunk = await Future.wait([
        for (final id in ids.skip(i).take(8))
          api.get<Map<String, dynamic>>('/batches/$id'),
      ]);
      for (final b in chunk) {
        batches[b['id'] as int] = b;
      }
    }
    return [
      for (final w in works)
        WorkerWork(
          work: StageWork.fromJson(w),
          modelId: batches[w['batch_id']]?['model_id'] as int?,
          modelName:
              batches[w['batch_id']]?['model_name'] as String? ??
              'Model tanlanmagan',
          next: Stage.tryParse(w['next_stage'] as String?),
          createdAt: DateTime.tryParse('${w['created_at'] ?? ''}'),
        ),
    ];
  }

  /// Bo'limda shu kuni hisoblangan ish haqi: hodim → so'm.
  Future<Map<int, int>> stageEarnings(
    Stage stage, {
    int? filialId,
    required DateTime date,
  }) async {
    final works = await _works({
      'stage': stage.api,
      'filial_id': filialId,
      'from': apiDate(date),
      'to': apiDate(date),
    });
    final map = <int, int>{};
    for (final w in works) {
      final id = w['worker_id'] as int;
      map[id] = (map[id] ?? 0) + ((w['amount_uzs'] as num?)?.toInt() ?? 0);
    }
    return map;
  }

  // ---- Qismlar (K, I, F): pul komplekt to'lganda yoziladi ----

  Future<List<PartCard>> parts(
    int workerId,
    Stage stage, {
    required DateTime from,
    required DateTime to,
  }) async => _list(
    await api.get<List<dynamic>>(
      '/production/parts',
      query: {
        'worker_id': workerId,
        'stage': stage.api,
        'from': apiDate(from),
        'to': apiDate(to),
      },
    ),
  ).map(PartCard.fromJson).toList();

  /// Qism bajarildi. Qaytadi: (to'lgan komplekt, yozilgan ish haqi).
  Future<(int, int)> donePart({
    required Stage stage,
    required int workerId,
    required int modelId,
    required List<String> parts,
    required int qty,
    required DateTime date,
    Stage? next,
    required String key,
  }) async {
    final j = await api.post<Map<String, dynamic>>(
      '/production/parts',
      data: {
        'stage': stage.api,
        'worker_id': workerId,
        'model_id': modelId,
        'parts': parts,
        'qty': qty,
        'date': apiDate(date),
        'next_stage': next?.api,
      },
      idempotencyKey: key,
    );
    return (
      (j['komplekt'] as num?)?.toInt() ?? 0,
      (j['amount_uzs'] as num?)?.toInt() ?? 0,
    );
  }

  Future<void> deletePart(int id) =>
      api.delete<dynamic>('/production/parts/$id');

  Future<void> deleteTake(int id) => api.delete<dynamic>('/takes/$id');

  // ---- Ombor → sotuvchi ----

  Future<List<SellerRef>> sellers() async =>
      _list(await api.get<List<dynamic>>('/stock/sellers'))
          .map(SellerRef.fromJson)
          .toList();

  Future<List<HeldRow>> held({int? sellerId, int? filialId}) async => _list(
    await api.get<List<dynamic>>(
      '/stock/held',
      query: {'seller_id': sellerId, 'filial_id': filialId},
    ),
  ).map(HeldRow.fromJson).toList();

  Future<void> handover({
    required int sellerId,
    required int filialId,
    required DateTime date,
    required bool give,
    required List<(int modelId, int qty)> items,
    required String key,
  }) => api.post<dynamic>(
    '/stock/handovers',
    data: {
      'seller_id': sellerId,
      'filial_id': filialId,
      'date': apiDate(date),
      'kind': give ? 'give' : 'return',
      'items': [
        for (final (m, q) in items) {'model_id': m, 'qty': q},
      ],
    },
    idempotencyKey: key,
  );

  // ---- Kassa ----

  Future<Cash> cash({String? from, String? to}) async => Cash.fromJson(
    await api.get<Map<String, dynamic>>(
      '/cash',
      query: {'from': from, 'to': to},
    ),
  );

  Future<List<Exchange>> exchanges() async {
    final page = await api.get<Map<String, dynamic>>(
      '/cash/exchanges',
      query: {'limit': 100},
    );
    return _list(page['items']).map(Exchange.fromJson).toList();
  }

  Future<void> addExchange({
    required bool toUzs,
    required String usd,
    required String rate,
    required DateTime date,
    String? note,
    required String key,
  }) => api.post<dynamic>(
    '/cash/exchanges',
    data: {
      'direction': toUzs ? 'usd_to_uzs' : 'uzs_to_usd',
      'usd_amount': usd,
      'rate': rate,
      'date': apiDate(date),
      'note': note,
    },
    idempotencyKey: key,
  );

  Future<void> deleteExchange(int id) =>
      api.delete<dynamic>('/cash/exchanges/$id');
}

/// Bo'limlar xulosasi (tanlangan filial).
final stageSummariesProvider = FutureProvider.autoDispose<List<StageSummary>>(
  (ref) => ref
      .watch(productionRepositoryProvider)
      .stages(filialId: ref.watch(selectedFilialProvider)),
);

/// Bo'lim hodimlari va ulardagi ish.
final stageBoardProvider = FutureProvider.autoDispose
    .family<List<WorkerRow>, Stage>(
      (ref, stage) => ref
          .watch(productionRepositoryProvider)
          .workers(stage, filialId: ref.watch(selectedFilialProvider)),
    );

/// Bo'limda kutayotgan ish, model bo'yicha.
final stageWaitingProvider = FutureProvider.autoDispose
    .family<List<ModelQty>, Stage>(
      (ref, stage) => ref
          .watch(productionRepositoryProvider)
          .waiting(stage, filialId: ref.watch(selectedFilialProvider)),
    );

/// Bo'lim hodimlarining bugungi ish haqi (hodim → so'm).
final stageEarningsProvider = FutureProvider.autoDispose
    .family<Map<int, int>, Stage>(
      (ref, stage) => ref
          .watch(productionRepositoryProvider)
          .stageEarnings(
            stage,
            filialId: ref.watch(selectedFilialProvider),
            date: today(),
          ),
    );

/// Hodimning shu oydagi qismlari: (hodim, bo'lim).
final workerPartsProvider = FutureProvider.autoDispose
    .family<List<PartCard>, (int, Stage)>((ref, k) {
      final t = today();
      return ref
          .watch(productionRepositoryProvider)
          .parts(
            k.$1,
            k.$2,
            from: DateTime(t.year, t.month),
            to: DateTime(t.year, t.month + 1, 0),
          );
    });

/// Hodim bajargan ishlar: (hodim, dan, gacha).
final workerWorksProvider = FutureProvider.autoDispose
    .family<List<WorkerWork>, (int, DateTime, DateTime)>(
      (ref, k) => ref
          .watch(productionRepositoryProvider)
          .workerWorks(k.$1, from: k.$2, to: k.$3),
    );

/// Bo'lim o'zgargandan keyin hamma ko'rsatkichlarni yangilash. Oylik ham:
/// ish haqi bajarilgan ishdan chiqadi.
void refreshProduction(WidgetRef ref) {
  ref.invalidate(stageSummariesProvider);
  ref.invalidate(stageBoardProvider);
  ref.invalidate(stageWaitingProvider);
  ref.invalidate(stageEarningsProvider);
  ref.invalidate(workerWorksProvider);
  ref.invalidate(workerPartsProvider);
  invalidatePayroll(ref);
}
