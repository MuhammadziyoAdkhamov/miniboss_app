import '../../../core/domain/stage.dart';
import '../../batches/domain/batch.dart';

int _i(Object? v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

/// `GET /production/stages`: bo'lim bo'yicha qisqa ko'rsatkichlar.
class StageSummary {
  const StageSummary({
    required this.stage,
    required this.workers,
    required this.waiting,
    required this.given,
    required this.inProcess,
    required this.doneToday,
    this.ready = 0,
  });

  factory StageSummary.fromJson(Map<String, dynamic> j) => StageSummary(
    stage: Stage.parse('${j['stage']}'),
    workers: _i(j['workers']),
    waiting: _i(j['waiting']),
    given: _i(j['given']),
    inProcess: _i(j['in_process']),
    doneToday: _i(j['done_today']),
    ready: _i(j['ready']),
  );

  final Stage stage;
  final int workers;

  /// Bo'limga kelgan, hali hech kimga berilmagan dona.
  final int waiting;

  /// Hodimga berilgan, hali boshlanmagan dona.
  final int given;

  /// Hodim ishlayotgan dona.
  final int inProcess;
  final int doneToday;

  /// Shu bo'limda bajarilgan, keyingi bo'lim hali olmagan dona.
  final int ready;
}

/// Model bo'yicha son (`ModelQty`).
class ModelQty {
  const ModelQty({
    required this.modelId,
    required this.modelName,
    this.color,
    required this.qty,
  });

  factory ModelQty.fromJson(Map<String, dynamic> j) => ModelQty(
    modelId: _i(j['model_id']),
    modelName: '${j['model_name'] ?? ''}',
    color: j['color'] as String?,
    qty: _i(j['qty']),
  );

  final int modelId;
  final String modelName;
  final String? color;
  final int qty;

  String get label =>
      color == null || color!.isEmpty ? modelName : '$modelName, $color';
}

/// Bichuvchidagi ish (partiya).
class CutJob {
  const CutJob({
    required this.batchId,
    required this.code,
    this.modelName,
    this.color,
    required this.kg,
    required this.cutQty,
    required this.started,
  });

  factory CutJob.fromJson(Map<String, dynamic> j) => CutJob(
    batchId: _i(j['batch_id']),
    code: '${j['code'] ?? ''}',
    modelName: j['model_name'] as String?,
    color: j['color'] as String?,
    kg: '${j['kg'] ?? '0'}',
    cutQty: _i(j['cut_qty']),
    started: j['started'] == true,
  );

  final int batchId;
  final String code;
  final String? modelName;
  final String? color;
  final String kg;
  final int cutQty;
  final bool started;
}

/// `GET /production/stages/{stage}/workers`: bo'lim hodimi va undagi ish.
class WorkerRow {
  const WorkerRow({
    required this.workerId,
    required this.fullName,
    required this.given,
    this.givenKg,
    required this.inProcess,
    required this.done,
    this.givenByModel = const [],
    this.inProcessByModel = const [],
    this.cutJobs = const [],
  });

  factory WorkerRow.fromJson(Map<String, dynamic> j) {
    List<ModelQty> mq(Object? v) => [
      for (final e in (v as List?) ?? const [])
        ModelQty.fromJson(e as Map<String, dynamic>),
    ];
    return WorkerRow(
      workerId: _i(j['worker_id']),
      fullName: '${j['full_name'] ?? ''}',
      given: _i(j['given']),
      givenKg: j['given_kg'] as String?,
      inProcess: _i(j['in_process']),
      done: _i(j['done']),
      givenByModel: mq(j['given_by_model']),
      inProcessByModel: mq(j['in_process_by_model']),
      cutJobs: [
        for (final e in (j['cut_jobs'] as List?) ?? const [])
          CutJob.fromJson(e as Map<String, dynamic>),
      ],
    );
  }

  final int workerId;
  final String fullName;
  final int given;
  final String? givenKg;
  final int inProcess;
  final int done;
  final List<ModelQty> givenByModel;
  final List<ModelQty> inProcessByModel;
  final List<CutJob> cutJobs;

  bool get hasWork => given > 0 || inProcess > 0 || cutJobs.isNotEmpty;

  /// Hodimdagi jami (berilgan + jarayonda) — model bo'yicha.
  List<ModelQty> get heldByModel {
    final map = <int, ModelQty>{};
    for (final m in [...inProcessByModel, ...givenByModel]) {
      final old = map[m.modelId];
      map[m.modelId] = old == null
          ? m
          : ModelQty(
              modelId: m.modelId,
              modelName: m.modelName,
              color: m.color,
              qty: old.qty + m.qty,
            );
    }
    return map.values.toList();
  }
}

/// Bitta qism: davrda nechta va komplektga kirmay nechta ortgan.
class PartQty {
  const PartQty(this.part, this.qty, this.left);

  factory PartQty.fromJson(Map<String, dynamic> j) =>
      PartQty('${j['part'] ?? ''}', _i(j['qty']), _i(j['left']));

  final String part;
  final int qty;
  final int left;
}

/// Qism yozuvi.
class PartEntry {
  const PartEntry(this.id, this.part, this.qty, this.date);

  factory PartEntry.fromJson(Map<String, dynamic> j) => PartEntry(
    _i(j['id']),
    '${j['part'] ?? ''}',
    _i(j['qty']),
    '${j['date'] ?? ''}',
  );

  final int id;
  final String part;
  final int qty;
  final String date;
}

/// `GET /production/parts`: hodim qismlab tikkan model.
class PartCard {
  const PartCard({
    required this.modelId,
    required this.modelName,
    this.color,
    required this.komplekt,
    required this.parts,
    required this.entries,
  });

  factory PartCard.fromJson(Map<String, dynamic> j) => PartCard(
    modelId: _i(j['model_id']),
    modelName: '${j['model_name'] ?? ''}',
    color: j['color'] as String?,
    komplekt: _i(j['komplekt']),
    parts: [
      for (final e in (j['parts'] as List?) ?? const [])
        PartQty.fromJson(e as Map<String, dynamic>),
    ],
    entries: [
      for (final e in (j['entries'] as List?) ?? const [])
        PartEntry.fromJson(e as Map<String, dynamic>),
    ],
  );

  final int modelId;
  final String modelName;
  final String? color;
  final int komplekt;
  final List<PartQty> parts;
  final List<PartEntry> entries;

  String get label =>
      color == null || color!.isEmpty ? modelName : '$modelName, $color';

  int leftOf(String part) =>
      parts.where((p) => p.part == part).fold(0, (a, p) => a + p.left);

  /// Chala komplektlar soni (eng ko'p ortgan qism).
  int get open => parts.fold(0, (a, p) => p.left > a ? p.left : a);

  /// Eng ko'p ortgan qismga yetishi uchun qaysi qismdan nechta kerak.
  List<(String, int)> get missing {
    final top = open;
    return [
      for (final p in parts)
        if (p.left < top) (p.part, top - p.left),
    ];
  }
}

/// Sotuvchi (`SellerRef`).
class SellerRef {
  const SellerRef(this.id, this.fullName);

  factory SellerRef.fromJson(Map<String, dynamic> j) =>
      SellerRef(_i(j['id']), '${j['full_name'] ?? ''}');

  final int id;
  final String fullName;
}

/// Sotuvchidagi mahsulot (`HeldRow`).
class HeldRow {
  const HeldRow({
    required this.sellerId,
    required this.sellerName,
    required this.filialId,
    required this.modelId,
    required this.modelName,
    this.color,
    required this.qty,
  });

  factory HeldRow.fromJson(Map<String, dynamic> j) => HeldRow(
    sellerId: _i(j['seller_id']),
    sellerName: '${j['seller_name'] ?? ''}',
    filialId: _i(j['filial_id']),
    modelId: _i(j['model_id']),
    modelName: '${j['model_name'] ?? ''}',
    color: j['color'] as String?,
    qty: _i(j['qty']),
  );

  final int sellerId;
  final String sellerName;
  final int filialId;
  final int modelId;
  final String modelName;
  final String? color;
  final int qty;

  String get label =>
      color == null || color!.isEmpty ? modelName : '$modelName, $color';
}

/// Kassa bir valyuta tomoni (`Side`).
class CashSide {
  const CashSide(
    this.salesIn,
    this.exchangeIn,
    this.rawOut,
    this.expenseOut,
    this.wagesOut,
    this.exchangeOut,
    this.net,
  );

  factory CashSide.fromJson(Map<String, dynamic> j) {
    double d(String k) => double.tryParse('${j[k] ?? 0}') ?? 0;
    return CashSide(
      d('sales_in'),
      d('exchange_in'),
      d('raw_out'),
      d('expense_out'),
      d('wages_out'),
      d('exchange_out'),
      d('net'),
    );
  }

  final double salesIn;
  final double exchangeIn;
  final double rawOut;
  final double expenseOut;
  final double wagesOut;
  final double exchangeOut;
  final double net;
}

/// `GET /cash`.
class Cash {
  const Cash(this.usd, this.uzs, this.balanceUsd, this.balanceUzs);

  factory Cash.fromJson(Map<String, dynamic> j) => Cash(
    CashSide.fromJson(j['usd'] as Map<String, dynamic>),
    CashSide.fromJson(j['uzs'] as Map<String, dynamic>),
    double.tryParse('${j['balance_usd'] ?? 0}') ?? 0,
    double.tryParse('${j['balance_uzs'] ?? 0}') ?? 0,
  );

  final CashSide usd;
  final CashSide uzs;
  final double balanceUsd;
  final double balanceUzs;
}

/// Valyuta ayirboshlash (`ExchangeOut`).
class Exchange {
  const Exchange({
    required this.id,
    required this.toUzs,
    required this.usd,
    required this.rate,
    required this.uzs,
    required this.date,
    this.note,
  });

  factory Exchange.fromJson(Map<String, dynamic> j) => Exchange(
    id: _i(j['id']),
    toUzs: j['direction'] == 'usd_to_uzs',
    usd: double.tryParse('${j['usd_amount'] ?? 0}') ?? 0,
    rate: double.tryParse('${j['rate'] ?? 0}') ?? 0,
    uzs: _i(j['uzs_amount']),
    date: '${j['date'] ?? ''}',
    note: j['note'] as String?,
  );

  final int id;
  final bool toUzs;
  final double usd;
  final double rate;
  final int uzs;
  final String date;
  final String? note;
}

/// Hodimga berilgan yoki jarayonga o'tkazilgan yozuv (`TakeOut`), hali
/// bajarilmagan — qaytarib olish mumkin.
class WorkTake {
  const WorkTake({
    required this.id,
    required this.modelName,
    required this.started,
    required this.qty,
    required this.date,
  });

  final int id;
  final String modelName;

  /// `true` — jarayonga o'tkazilgan, `false` — faqat berilgan.
  final bool started;
  final int qty;
  final String date;
}

/// Bitta bichuv javobidan ([batch] = `BatchDetail`) hodimning qaytarib olsa
/// bo'ladigan yozuvlari, yangisi birinchi. Bajarilgan ish avval jarayondagidan,
/// keyin berilganidan olinadi, shuning uchun qoldiqdan katta yozuv chiqmaydi.
List<WorkTake> undoableTakes(
  Map<String, dynamic> batch, {
  required String stage,
  required int workerId,
}) {
  Iterable<Map<String, dynamic>> mine(String key) =>
      ((batch[key] as List?) ?? const []).cast<Map<String, dynamic>>().where(
        (e) => e['stage'] == stage && _i(e['worker_id']) == workerId,
      );
  final takes = mine('takes').toList();
  int sum(Iterable<Map<String, dynamic>> l) =>
      l.fold(0, (a, e) => a + _i(e['qty']));
  bool isStart(Map<String, dynamic> e) => e['kind'] == 'start';
  final done = sum(mine('works'));
  final started = sum(takes.where(isStart));
  final given = sum(takes.where((e) => !isStart(e)));
  final inProcess = started > done ? started - done : 0;
  final idle = given - done - inProcess;
  final out = [
    for (final t in takes)
      if (_i(t['qty']) <= (isStart(t) ? inProcess : idle))
        WorkTake(
          id: _i(t['id']),
          modelName: '${batch['model_name'] ?? ''}',
          started: isStart(t),
          qty: _i(t['qty']),
          date: '${t['date'] ?? ''}',
        ),
  ];
  return out..sort((a, b) => b.id.compareTo(a.id));
}

/// Hodim bajargan ish (`WorkOut` + model nomi).
class WorkerWork {
  const WorkerWork({
    required this.work,
    this.modelId,
    required this.modelName,
    this.next,
    this.createdAt,
  });

  final StageWork work;
  final int? modelId;
  final String modelName;

  /// Ish qaysi bo'limga o'tgan (tanlanmagan bo'lsa `null`).
  final Stage? next;

  /// Yozuv kiritilgan vaqt.
  final DateTime? createdAt;
}

/// Bajarilgan ishlarni model bo'yicha guruhlaydi, tartib saqlanadi.
List<List<WorkerWork>> groupByModel(List<WorkerWork> works) {
  final map = <Object, List<WorkerWork>>{};
  for (final w in works) {
    (map[w.modelId ?? w.modelName] ??= []).add(w);
  }
  return map.values.toList();
}
