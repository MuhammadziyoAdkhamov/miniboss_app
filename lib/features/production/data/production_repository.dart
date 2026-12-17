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

  /// Kutayotgan ishdan to'g'ridan-to'g'ri hodimning jarayoniga. Bir nechta
  /// model yoki rang birga yoziladi: bittasi o'tmasa hech biri yozilmaydi.
  Future<void> start({
    required Stage stage,
    required int workerId,
    required List<(ModelQty, int)> items,
    required DateTime date,
    required String key,
  }) => api.post<dynamic>(
    '/production/start',
    data: {
      'stage': stage.api,
      'worker_id': workerId,
      'items': [
        for (final (m, qty) in items)
          {'model_id': m.modelId, 'color': m.cloth, 'qty': qty},
      ],
      'from_waiting': true,
      'date': apiDate(date),
    },
    idempotencyKey: key,
  );

  /// Bichuvchiga bitta modeldan bir nechta rang. Qaytadi: ochilgan ishlar.
  Future<List<int>> addCuts(Map<String, dynamic> body, String key) async {
    final j = await api.post<Map<String, dynamic>>(
      '/production/cuts',
      data: body,
      idempotencyKey: key,
    );
    return [for (final b in (j['batch_ids'] as List?) ?? const []) b as int];
  }

  /// Adashib yozilgan model yoki rangni hamma bo'limda tuzatish.
  Future<void> fix(
    List<int> batchIds, {
    int? modelId,
    String? cloth,
    required String key,
  }) => api.post<dynamic>(
    '/production/fix',
    data: {'batch_ids': batchIds, 'model_id': ?modelId, 'color': ?cloth},
    idempotencyKey: key,
  );

  /// Jarayondagi ishni bo'limda kutayotganlarga qaytarish.
  Future<void> giveBack({
    required Stage stage,
    required int workerId,
    required int modelId,
    required String cloth,
    required int qty,
    required String key,
  }) => api.post<dynamic>(
    '/production/return',
    data: {
      'stage': stage.api,
      'worker_id': workerId,
      'model_id': modelId,
      'color': cloth,
      'qty': qty,
      'date': apiDate(today()),
    },
    idempotencyKey: key,
  );

  Future<void> done({
    required Stage stage,
    required int workerId,
    required int modelId,
    required String cloth,
    required int qty,
    int brak = 0,
    String? brakNote,
    required DateTime date,
    Stage? next,
    required String key,
  }) => api.post<dynamic>(
    '/production/done',
    data: {
      'stage': stage.api,
      'worker_id': workerId,
      'model_id': modelId,
      'color': cloth,
      'qty': qty,
      'brak_qty': brak,
      'brak_note': ?brakNote,
      'date': apiDate(date),
      'next_stage': next?.api,
    },
    idempotencyKey: key,
  );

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
    return [
      for (final w in works)
        WorkerWork(
          work: StageWork.fromJson(w),
          modelId: (w['model_id'] as num?)?.toInt(),
          modelName: w['model_name'] as String? ?? 'Model tanlanmagan',
          cloth: w['color'] as String? ?? '',
          brak: (w['brak_qty'] as num?)?.toInt() ?? 0,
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

  /// Qismlar, har biri o'z sonida; bichuvda [batchId] ham kerak.
  /// Qaytadi: (to'lgan komplekt, yozilgan ish haqi).
  Future<(int, int)> donePart({
    required Stage stage,
    required int workerId,
    required int modelId,
    required String cloth,
    int? batchId,
    required Map<String, int> parts,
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
        'color': cloth,
        'batch_id': ?batchId,
        'items': [
          for (final e in parts.entries) {'part': e.key, 'qty': e.value},
        ],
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
