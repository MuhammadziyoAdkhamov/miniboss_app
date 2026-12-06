import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import 'package:uuid/uuid.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/sync/offline_writer.dart';
import '../../../core/utils/format.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../oylik/data/salary_repository.dart';
import '../../../data/demo/demo_deps.dart';
import '../../../data/local/database.dart';
import '../../../data/local/database_provider.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/stock_chain.dart';
import '../domain/work_models.dart';

abstract class WorkRepository {
  Future<List<Department>> departments();
  Future<List<Worker>> workers(int departmentId);
  Future<List<Worker>> allWorkers();
  Future<DepartmentDay> departmentDay(int departmentId);

  /// Bo'limning bugungi yozuvlari (ishchi qatorida model, rang, soni uchun).
  Future<List<WorkEntry>> departmentEntries(int departmentId);
  Future<List<DepartmentDay>> allDepartmentDays();
  Future<TodayEntries> writtenToday();

  /// Boshliq va admin: istalgan kun kiritilgan hamma yozuvlar.
  Future<TodayEntries> writtenOn(DateTime day);
  Future<List<WorkEntry>> myWork(int workerId);
  Future<List<WorkEntry>> workerEntries(
    int workerId,
    DateTime from,
    DateTime to,
  );

  /// Server id'sini qaytaradi (marker rasmi uchun); navbatga tushsa [QueuedWrite].
  Future<int?> addEntry(WorkDraft draft);

  /// Bichuv marker rasmi: [filePath] — telefondagi (yoki web'da blob) fayl.
  Future<void> setMarker(int entryId, String filePath);
  Future<void> deleteMarker(int entryId);
  Future<void> updateEntry(
    int id, {
    int? quantity,
    int? typeId,
    int? colorId,
    bool clearColor = false,
    String? note,
  });
  Future<void> deleteEntry(int id);

  /// Hamma kunlarning yozuvlari (bo'limlar zanjiri qoldig'i uchun).
  Future<List<WorkEntry>> allEntries();
}

class DemoWorkRepository implements WorkRepository {
  DemoWorkRepository(this._d, this._user);
  final DemoDeps _d;
  final AuthUser? _user;

  bool _isToday(DateTime d) => d == tashkentToday();

  /// Oddiy boshqaruvchi — faqat o'z filiali.
  int? get _branch =>
      _user?.role == Role.boshqaruvchi ? (_user?.branch ?? 1) : null;

  bool _visible(Worker w) => _branch == null || w.branch == _branch;

  void _ensureCanWrite() {
    if (_user != null && !_user.role.writesWork) {
      throw const ApiException(status: 403);
    }
  }

  void _ensurePeriodOpen(DateTime date) {
    final closed = _d.store.periods.any(
      (p) => p.closed && !date.isBefore(p.start) && !date.isAfter(p.end),
    );
    if (closed) {
      throw const ApiException(
        status: 400,
        detail: 'Давр ёпиқ: иш ёзувини ўзгартириш учун аввал даврни очинг',
      );
    }
  }

  Worker _worker(int id) {
    final worker = _d.store.workers.where((w) => w.id == id).firstOrNull;
    if (worker == null) throw const ApiException(status: 404);
    if (!_visible(worker) ||
        _user?.role == Role.sotuvchi ||
        (_user?.role == Role.tikuvchi && _user?.id != worker.id)) {
      throw const ApiException(status: 403);
    }
    return worker;
  }

  bool _isFinal(int departmentId) =>
      _d.store.departments.any((d) => d.id == departmentId && d.isFinal);

  /// Upakovka (yakuniy bo'lim) yozuvi tayyor mahsulot qoldig'iga qo'shiladi.
  /// Avval yangi holat qo'shiladi, keyin eskisi ayriladi; qoldiq yetmasa (sotilgan) — 400, hech narsa o'zgarmaydi.
  void _syncStock(WorkEntry? before, WorkEntry? after) {
    final undo = <void Function()>[];
    void apply(WorkEntry e, int sign) {
      if (!_isFinal(e.departmentId)) return;
      void move(int delta) => _d.store.adjustStock(
        modelId: e.modelId,
        typeId: e.typeId,
        colorId: e.colorId,
        sizeId: e.sizeId,
        delta: delta,
      );
      try {
        move(sign * e.quantity);
      } on ApiException {
        throw const ApiException(
          status: 400,
          detail: 'Бу маҳсулот сотилган: тайёр маҳсулот қолдиғи етмайди',
        );
      }
      undo.add(() => move(-sign * e.quantity));
    }

    try {
      if (after != null) apply(after, 1);
      if (before != null) apply(before, -1);
    } on ApiException {
      for (final u in undo.reversed) {
        u();
      }
      rethrow;
    }
  }

  @override
  Future<List<Department>> departments() async => _d.store.departments;

  @override
  Future<List<Worker>> workers(int departmentId) async => _d.store.workers
      .where((w) => w.departmentId == departmentId && w.active && _visible(w))
      .toList();

  @override
  Future<List<Worker>> allWorkers() async =>
      _d.store.workers.where(_visible).toList();

  @override
  Future<DepartmentDay> departmentDay(int departmentId) async {
    final dep = _d.store.departments.firstWhere((e) => e.id == departmentId);
    final today = _d.store.entries.where(
      (e) =>
          e.departmentId == departmentId &&
          _isToday(e.date) &&
          (_branch == null || _d.store.branchOf(e.workerId) == _branch),
    );
    final byWorker = <int, List<WorkEntry>>{};
    for (final e in today) {
      byWorker.putIfAbsent(e.workerId, () => []).add(e);
    }
    final workers = [
      for (final w in _d.store.workers)
        if (byWorker.containsKey(w.id))
          WorkerDay(
            worker: w,
            quantity: byWorker[w.id]!.fold(0, (a, e) => a + e.quantity),
            last: byWorker[w.id]!.last,
          ),
    ]..sort((a, b) => b.quantity.compareTo(a.quantity));
    return DepartmentDay(
      department: dep,
      total: workers.fold(0, (a, w) => a + w.quantity),
      workers: workers,
    );
  }

  @override
  Future<List<WorkEntry>> departmentEntries(int departmentId) async => _d
      .store
      .entries
      .where(
        (e) =>
            e.departmentId == departmentId &&
            _isToday(e.date) &&
            (_branch == null || _d.store.branchOf(e.workerId) == _branch),
      )
      .toList();

  @override
  Future<List<DepartmentDay>> allDepartmentDays() async => [
    for (final d in _d.store.departments) await departmentDay(d.id),
  ];

  @override
  Future<List<WorkEntry>> allEntries() async => _d.store.entries
      .where((e) => _branch == null || _d.store.branchOf(e.workerId) == _branch)
      .toList();

  @override
  Future<TodayEntries> writtenOn(DateTime day) async => TodayEntries(
    entries: _d.store.entries
        .where((e) => e.date == day && e.writerId != null)
        .toList()
        .reversed
        .toList(),
  );

  /// Boshqaruvchi — o'zi yozganlari; admin va boshliq — hammaning yozgani.
  @override
  Future<TodayEntries> writtenToday() async => TodayEntries(
    entries: _d.store.entries
        .where(
          (e) =>
              _isToday(e.date) &&
              e.writerId != null &&
              (_branch == null || e.writerId == _user?.id),
        )
        .toList()
        .reversed
        .toList(),
  );

  @override
  Future<List<WorkEntry>> myWork(int workerId) async {
    final worker = _worker(workerId);
    final entries = _d.store.entries
        .where((e) => e.workerId == worker.id)
        .toList();
    entries.sort((a, b) => b.date.compareTo(a.date));
    return entries;
  }

  @override
  Future<List<WorkEntry>> workerEntries(
    int workerId,
    DateTime from,
    DateTime to,
  ) async {
    final worker = _worker(workerId);
    return _d.store.entries
        .where(
          (e) =>
              e.workerId == worker.id &&
              !e.date.isBefore(from) &&
              !e.date.isAfter(to),
        )
        .toList();
  }

  @override
  Future<int?> addEntry(WorkDraft d) async {
    _ensureCanWrite();
    final worker = _worker(d.workerId);
    if (worker.departmentId != d.departmentId) {
      throw const ApiException(
        status: 400,
        detail: 'Ходим танланган бўлимга тегишли эмас',
      );
    }
    if (d.quantity <= 0) {
      throw const ApiException(
        status: 400,
        detail: 'Сони 0 дан катта бўлиши керак',
      );
    }
    final date = tashkentToday();
    _ensurePeriodOpen(date);
    final entry = WorkEntry(
      id: _d.store.nextId(),
      date: date,
      workerId: d.workerId,
      departmentId: d.departmentId,
      modelId: d.modelId,
      typeId: d.typeId,
      colorId: d.colorId,
      sizeId: d.sizeId,
      quantity: d.quantity,
      recordedAt: DateTime.now(),
      note: d.note,
      orderId: d.orderId,
      writerId: _user?.id,
    );
    _syncStock(null, entry);
    _d.store.entries.add(entry);
    _d.notify();
    return entry.id;
  }

  void _setMarker(int entryId, String? marker) {
    final i = _index(entryId);
    if (i < 0) return;
    final e = _d.store.entries[i];
    _checkEditable(e);
    _d.store.entries[i] = WorkEntry(
      id: e.id,
      date: e.date,
      workerId: e.workerId,
      departmentId: e.departmentId,
      modelId: e.modelId,
      typeId: e.typeId,
      colorId: e.colorId,
      sizeId: e.sizeId,
      quantity: e.quantity,
      recordedAt: e.recordedAt,
      note: e.note,
      orderId: e.orderId,
      writerId: e.writerId,
      marker: marker,
    );
    _d.notify();
  }

  @override
  Future<void> setMarker(int entryId, String filePath) async =>
      _setMarker(entryId, filePath);

  @override
  Future<void> deleteMarker(int entryId) async => _setMarker(entryId, null);

  int _index(int id) => _d.store.entries.indexWhere((e) => e.id == id);

  /// Boshqaruvchi faqat o'zi yozgan bugungi yozuvni o'zgartiradi; admin — istalganini.
  void _checkEditable(WorkEntry e) {
    _ensureCanWrite();
    _ensurePeriodOpen(e.date);
    if (_branch == null) return;
    if (!_isToday(e.date) || e.writerId != _user?.id) {
      throw const ApiException(
        status: 403,
        detail: 'Фақат ўзингиз ёзган бугунги ёзувни ўзгартириш мумкин',
      );
    }
  }

  @override
  Future<void> updateEntry(
    int id, {
    int? quantity,
    int? typeId,
    int? colorId,
    bool clearColor = false,
    String? note,
  }) async {
    final i = _index(id);
    if (i < 0) throw const ApiException(status: 404);
    if (quantity != null && quantity <= 0) {
      throw const ApiException(
        status: 400,
        detail: 'Сони 0 дан катта бўлиши керак',
      );
    }
    final before = _d.store.entries[i];
    _checkEditable(before);
    final after = before.copyWith(
      quantity: quantity,
      typeId: typeId,
      colorId: colorId,
      clearColorId: clearColor,
      note: note,
    );
    _syncStock(before, after);
    _d.store.entries[i] = after;
    _d.notify();
  }

  @override
  Future<void> deleteEntry(int id) async {
    final i = _index(id);
    if (i < 0) throw const ApiException(status: 404);
    _checkEditable(_d.store.entries[i]);
    _syncStock(_d.store.entries[i], null);
    _d.store.entries.removeAt(i);
    _d.notify();
  }
}

/// Server (docs/openapi.json): /bolimlar, /ish-yozuvlari. Huquqlarni server tekshiradi.
class ApiWorkRepository implements WorkRepository {
  ApiWorkRepository(this._ref, this._user);
  final Ref _ref;
  final AuthUser? _user;

  /// So'rov bo'yicha oxirgi muvaffaqiyatli javob: internet yo'qolsa xato
  /// o'rniga shu (navbatdagi yozuvlar bilan) ko'rsatiladi. Ro'yxatlar telefon
  /// bazasiga ham yoziladi — ilova qayta ochilganda ham internetsiz ko'rinadi.
  final _cache = <String, Object>{};

  /// Ishchi ismlari: navbatdagi yozuvni bo'lim hisobiga qo'shish uchun.
  final _names = <int, String>{};

  Dio get _dio => _ref.read(dioProvider);

  AppDatabase get _db => _ref.read(databaseProvider);

  void _refresh() => refreshWorkLists(_ref);

  /// Internet xatosida — shu so'rovning oxirgi natijasi, u ham bo'lmasa
  /// [orElse]; boshqa xatolar o'zgarishsiz qaytadi.
  Future<T> _read<T extends Object>(
    String key,
    Future<T> Function() fetch, {
    T? orElse,
  }) async {
    final saveKey = 'kesh:${_user?.id}:$key';
    try {
      final value = await apiCall(fetch);
      _cache[key] = value;
      if (value is List) {
        try {
          await _db.setMeta(saveKey, jsonEncode(value));
        } on Object {
          // Telefon xotirasiga yozilmasa ham ekran ishlayveradi.
        }
      }
      return value;
    } on ApiException catch (e) {
      if (!e.isNetwork) rethrow;
      final cached = _cache[key];
      if (cached is T) return cached;
      if (orElse is List) {
        final saved = await _db.getMeta(saveKey);
        if (saved != null) {
          final rows = [
            for (final r in jsonDecode(saved) as List)
              Map<String, dynamic>.from(r as Map),
          ];
          if (rows is T) return rows as T;
        }
      }
      if (orElse != null) return orElse;
      rethrow;
    }
  }

  Future<List<WorkEntry>> _pending(
    AppDatabase db, [
    Set<String> serverUuids = const {},
  ]) async => pendingWorkEntries(
    await db.select(db.outbox).get(),
    today: tashkentToday(),
    serverUuids: serverUuids,
    writerId: _user?.id,
  );

  /// Server qatorlari + [test]dan o'tgan navbatdagi (yuborilmagan) yozuvlar.
  Future<List<WorkEntry>> _merged(
    AppDatabase db,
    List<Map<String, dynamic>> rows,
    bool Function(WorkEntry e) test,
  ) async => mergePendingEntries(
    [for (final j in rows) _entry(j)],
    (await _pending(db, {
      for (final j in rows) ?j['uuid']?.toString(),
    })).where(test),
  );

  List<Worker> _remember(List<Worker> workers) {
    for (final w in workers) {
      if (w.fio.isNotEmpty) _names[w.id] = w.fio;
    }
    return workers;
  }

  static WorkEntry _entry(Map<String, dynamic> j) => WorkEntry(
    id: asInt(j['id']) ?? 0,
    date: parseDay(j['sana'].toString()),
    workerId: asInt(j['ishchi_id']) ?? 0,
    departmentId: asInt(j['bolim_id']) ?? 0,
    modelId: asInt(j['model_id']) ?? 0,
    typeId: asInt(j['tur_id']) ?? 0,
    colorId: asInt(j['rang_id']),
    sizeId: asInt(j['razmer_id']),
    quantity: asInt(j['soni']) ?? 0,
    recordedAt: j['yaratilgan'] == null
        ? null
        : parseUtc(j['yaratilgan'].toString()),
    note: j['izoh']?.toString(),
    orderId: asInt(j['buyurtma_id']),
    writerId: asInt(j['yozgan_id']),
    marker: j['marker_rasm']?.toString(),
  );

  static Worker _worker(Map<String, dynamic> j, {int? departmentId}) => Worker(
    id: asInt(j['id'] ?? j['ishchi_id']) ?? 0,
    fio: j['fio']?.toString() ?? '',
    departmentId: asInt(j['bolim_id']) ?? departmentId ?? 0,
    branch: asInt(j['filial_id']) ?? 0,
    active: j['faol'] as bool? ?? true,
  );

  Future<List<Map<String, dynamic>>> _rows(Map<String, Object> query) async =>
      asRows(
        (await _dio.get(
          '/ish-yozuvlari',
          queryParameters: {...query, 'limit': 2000},
        )).data,
      );

  /// Xom qatorlar telefonda saqlanadi: internetsiz ham bo'limlar (va bosh
  /// sahifadagi katta tugmalar) ishlaydi.
  Future<List<Map<String, dynamic>>> _savedRows(
    String key,
    String path, [
    Map<String, Object>? query,
  ]) => _read(
    key,
    () async => asRows((await _dio.get(path, queryParameters: query)).data),
    orElse: const <Map<String, dynamic>>[],
  );

  @override
  Future<List<Department>> departments() async {
    final rows = [...await _savedRows('bolimlar', '/bolimlar')]
      ..sort(
        (a, b) => (asInt(a['tartib']) ?? 0).compareTo(asInt(b['tartib']) ?? 0),
      );
    // Bir nechta filial bo'lsa, hammasini ko'radigan (bos) uchun bir xil
    // nomli bo'limlar ajralsin: "Tikuv · Chilonzor".
    final branchIds = {for (final j in rows) asInt(j['filial_id'])}
      ..remove(null);
    var branchNames = const <int, String>{};
    if (branchIds.length > 1) {
      try {
        branchNames = {
          for (final f in asRows((await _dio.get('/filiallar')).data))
            asInt(f['id']) ?? 0: f['nomi']?.toString() ?? '',
        };
      } on Object {
        // Filial nomisiz ham ishlaydi.
      }
    }
    return [
      for (final j in rows)
        Department(
          asInt(j['id']) ?? 0,
          [
            j['nomi']?.toString() ?? '',
            if (branchNames[asInt(j['filial_id'])] case final f?
                when f.trim().isNotEmpty)
              f.trim(),
          ].join(' · '),
          isFinal: j['yakuniy_bosqich'] == true,
          branchId: asInt(j['filial_id']),
        ),
    ];
  }

  @override
  Future<List<Worker>> workers(int departmentId) async => _remember([
    for (final j in await _savedRows(
      'ishchilar:$departmentId',
      '/bolimlar/$departmentId/ishchilar',
    ))
      _worker(j, departmentId: departmentId),
  ]);

  @override
  Future<List<Worker>> allWorkers() async => _remember([
    for (final j in await _savedRows('tikuvchilar', '/foydalanuvchilar', {
      'rol': 'tikuvchi',
      'faqat_faol': false,
    }))
      _worker(j),
  ]);

  /// Bugungi hisob + navbatdagi yozuvlar. Javobda uuid yo'q — navbatdagisi
  /// yuborilgach ro'yxat qayta o'qiladi (refreshWorkLists).
  @override
  Future<DepartmentDay> departmentDay(int departmentId) async {
    final db = _db;
    final today = apiDate(tashkentToday());
    final day = await _read('day:$departmentId:$today', () async {
      final j =
          (await _dio.get(
                '/bolimlar/$departmentId/bugun',
                queryParameters: {'sana': today},
              )).data
              as Map<String, dynamic>;
      final workers = [
        for (final w in asRows(j['ishchilar']))
          WorkerDay(
            worker: Worker(
              id: asInt(w['ishchi_id']) ?? 0,
              fio: w['fio']?.toString() ?? '',
              departmentId: departmentId,
            ),
            quantity: asInt(w['dona']) ?? 0,
          ),
      ]..sort((a, b) => b.quantity.compareTo(a.quantity));
      return DepartmentDay(
        department: Department(departmentId, j['nomi']?.toString() ?? ''),
        total: asInt(j['jami_dona']) ?? 0,
        workers: workers,
      );
    });
    return departmentDayWithPending(day, await _pending(db), names: _names);
  }

  @override
  Future<List<WorkEntry>> departmentEntries(int departmentId) async {
    final db = _db;
    final today = apiDate(tashkentToday());
    final rows = await _read(
      'dept:$departmentId:$today',
      () => _rows({'sana': today, 'bolim_id': departmentId}),
      orElse: const <Map<String, dynamic>>[],
    );
    return _merged(db, rows, (e) => e.departmentId == departmentId);
  }

  @override
  Future<List<DepartmentDay>> allDepartmentDays() async {
    final days = <DepartmentDay>[];
    for (final d in await departments()) {
      try {
        final day = await departmentDay(d.id);
        days.add(
          DepartmentDay(department: d, total: day.total, workers: day.workers),
        );
      } on ApiException catch (e) {
        if (!e.isNetwork) rethrow;
        // Internet yo'q: tugma ishlayveradi, soni o'rniga "yangilash" belgisi.
        days.add(
          DepartmentDay(
            department: d,
            total: 0,
            workers: const [],
            stale: true,
          ),
        );
      }
    }
    return days;
  }

  /// Server bir so'rovda ko'pi bilan 2000 ta beradi (yangilari birinchi):
  /// to'lsa, eng eski kundan boshlab yana so'raladi, takrorlar id bo'yicha
  /// tashlanadi.
  @override
  Future<List<WorkEntry>> allEntries() async {
    final db = _db;
    final rows = await _read('all', () async {
      final byId = <Object?, Map<String, dynamic>>{};
      Map<String, Object> query = const {};
      for (var page = 0; page < 50; page++) {
        final batch = await _rows(query);
        final before = byId.length;
        for (final j in batch) {
          byId[j['id']] = j;
        }
        if (batch.length < 2000 || byId.length == before) break;
        final oldest = batch
            .map((j) => j['sana'].toString())
            .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
        query = {'gacha': oldest};
      }
      return byId.values.toList();
    }, orElse: const <Map<String, dynamic>>[]);
    return _merged(db, rows, (_) => true);
  }

  @override
  Future<TodayEntries> writtenOn(DateTime day) async {
    final rows = await _rows({'sana': apiDate(day)});
    return TodayEntries(entries: [for (final j in rows) _entry(j)]);
  }

  /// Boshqaruvchi — o'zi yozganlari; admin va boshliq — bugungi hamma yozuv.
  @override
  Future<TodayEntries> writtenToday() async {
    final db = _db;
    final today = apiDate(tashkentToday());
    final rows = await _read(
      'today:$today',
      () async => _user?.role == Role.boshqaruvchi
          ? asRows(
              ((await _dio.get('/ish-yozuvlari/bugun-yozganlarim')).data
                  as Map<String, dynamic>)['yozuvlar'],
            )
          : await _rows({'sana': today}),
      orElse: const <Map<String, dynamic>>[],
    );
    return TodayEntries(entries: await _merged(db, rows, (_) => true));
  }

  @override
  Future<List<WorkEntry>> myWork(int workerId) async {
    final db = _db;
    final self = _user?.role == Role.tikuvchi && _user?.id == workerId;
    final rows = await _read(
      'my:$workerId',
      () async => self
          ? asRows((await _dio.get('/men/ish-yozuvlari')).data)
          : await _rows({'ishchi_id': workerId}),
      orElse: const <Map<String, dynamic>>[],
    );
    return (await _merged(db, rows, (e) => e.workerId == workerId))
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<List<WorkEntry>> workerEntries(
    int workerId,
    DateTime from,
    DateTime to,
  ) async {
    final db = _db;
    final rows = await _read(
      'entries:$workerId:${apiDate(from)}:${apiDate(to)}',
      () => _rows({
        'ishchi_id': workerId,
        'dan': apiDate(from),
        'gacha': apiDate(to),
      }),
      orElse: const <Map<String, dynamic>>[],
    );
    return _merged(
      db,
      rows,
      (e) =>
          e.workerId == workerId &&
          !e.date.isBefore(from) &&
          !e.date.isAfter(to),
    );
  }

  Map<String, Object?> _body(WorkDraft d) => {
    'uuid': const Uuid().v4(),
    'ishchi_id': d.workerId,
    'bolim_id': d.departmentId,
    'model_id': d.modelId,
    'tur_id': d.typeId,
    'rang_id': ?d.colorId,
    'razmer_id': ?d.sizeId,
    'soni': d.quantity,
    if (d.note != null && d.note!.isNotEmpty) 'izoh': d.note,
    'buyurtma_id': ?d.orderId,
    ...?d.cut?.toApi(),
    // Yozilgan kun: internetsiz yozilib keyin yuborilsa ham o'sha kunda qoladi.
    'sana': apiDate(tashkentToday()),
  };

  @override
  Future<int?> addEntry(WorkDraft d) async {
    // Internet bo'lmasa navbatga tushadi (uuid bor — takror yozilmaydi).
    final r = await _ref
        .read(offlineWriterProvider)
        .send('POST', '/ish-yozuvlari', _body(d));
    _refresh();
    return switch (r) {
      Queued() => throw const QueuedWrite(),
      Sent(:final data) => data is Map ? asInt(data['id']) : null,
    };
  }

  /// PUT /ish-yozuvlari/{id}/marker (multipart "fayl", 5 MB gacha).
  /// Baytlar XFile orqali o'qiladi: telefonda ham, web'da ham ishlaydi.
  @override
  Future<void> setMarker(int entryId, String filePath) => apiCall(() async {
    final file = XFile(filePath);
    final name = file.name.isEmpty ? 'marker.jpg' : file.name;
    await _dio.put(
      '/ish-yozuvlari/$entryId/marker',
      data: FormData.fromMap({
        'fayl': MultipartFile.fromBytes(
          await file.readAsBytes(),
          filename: name,
          contentType: DioMediaType('image', switch (name
              .split('.')
              .last
              .toLowerCase()) {
            'png' => 'png',
            'webp' => 'webp',
            _ => 'jpeg',
          }),
        ),
      }),
    );
    _refresh();
  });

  @override
  Future<void> deleteMarker(int entryId) => apiCall(() async {
    await _dio.delete('/ish-yozuvlari/$entryId/marker');
    _refresh();
  });

  /// Server faqat soni/izohni o'zgartiradi: qism (tur) yoki rang boshqa
  /// bo'lsa — yangi yozuv qo'shilib, eskisi o'chiriladi.
  @override
  Future<void> updateEntry(
    int id, {
    int? quantity,
    int? typeId,
    int? colorId,
    String? note,
    bool clearColor = false,
  }) async {
    // Faqat soni/izoh o'zgarsa — oddiy PUT: internet bo'lmasa navbatga tushadi.
    if (typeId == null && colorId == null && !clearColor) {
      final r = await _ref.read(offlineWriterProvider).send(
        'PUT',
        '/ish-yozuvlari/$id',
        {'soni': ?quantity, 'izoh': ?note},
      );
      _refresh();
      if (r is Queued) throw const QueuedWrite();
      return;
    }
    return _replaceEntry(
      id,
      quantity: quantity,
      typeId: typeId,
      colorId: colorId,
      note: note,
      clearColor: clearColor,
    );
  }

  Future<void> _replaceEntry(
    int id, {
    int? quantity,
    int? typeId,
    int? colorId,
    String? note,
    bool clearColor = false,
  }) => apiCall(() async {
    final old = _entry(
      (await _dio.get('/ish-yozuvlari/$id')).data as Map<String, dynamic>,
    );
    final newColor = clearColor ? null : colorId ?? old.colorId;
    final newType = typeId ?? old.typeId;
    if (newColor != old.colorId || newType != old.typeId) {
      await _dio.post(
        '/ish-yozuvlari',
        data: _body(
          WorkDraft(
            workerId: old.workerId,
            departmentId: old.departmentId,
            modelId: old.modelId,
            typeId: newType,
            colorId: newColor,
            sizeId: old.sizeId,
            quantity: quantity ?? old.quantity,
            note: note ?? old.note,
            orderId: old.orderId,
          ),
        ),
      );
      await _dio.delete('/ish-yozuvlari/$id');
    } else {
      await _dio.put(
        '/ish-yozuvlari/$id',
        data: {'soni': ?quantity, 'izoh': ?note},
      );
    }
    _refresh();
  });

  @override
  Future<void> deleteEntry(int id) async {
    final r = await _ref
        .read(offlineWriterProvider)
        .send('DELETE', '/ish-yozuvlari/$id', null);
    _refresh();
    if (r is Queued) throw const QueuedWrite();
  }
}

final workRepositoryProvider = Provider<WorkRepository>((ref) {
  final auth = ref.watch(authProvider);
  final user = auth is AuthLoggedIn ? auth.user : null;
  return ref.watch(apiModeProvider)
      ? ApiWorkRepository(ref, user)
      : DemoWorkRepository(demoDeps(ref), user);
});

final departmentsProvider = FutureProvider<List<Department>>(
  (ref) => ref.watch(workRepositoryProvider).departments(),
);
final workersProvider = FutureProvider.family<List<Worker>, int>(
  (ref, id) => ref.watch(workRepositoryProvider).workers(id),
);
final allWorkersProvider = FutureProvider<List<Worker>>(
  (ref) => ref.watch(workRepositoryProvider).allWorkers(),
);
final departmentDayProvider = FutureProvider.family<DepartmentDay, int>(
  (ref, id) => ref.watch(workRepositoryProvider).departmentDay(id),
);
final departmentEntriesProvider = FutureProvider.family<List<WorkEntry>, int>(
  (ref, id) => ref.watch(workRepositoryProvider).departmentEntries(id),
);
final allDepartmentDaysProvider = FutureProvider<List<DepartmentDay>>(
  (ref) => ref.watch(workRepositoryProvider).allDepartmentDays(),
);

/// Bo'limlar zanjiri: har bosqichda turgan mol va qadoqlangani.
final stockChainProvider = FutureProvider<StockChain>((ref) async {
  final (departments, entries) = await (
    ref.watch(departmentsProvider.future),
    ref.watch(workRepositoryProvider).allEntries(),
  ).wait;
  return StockChain.from(departments, entries, tashkentToday());
});
final writtenTodayProvider = FutureProvider<TodayEntries>(
  (ref) => ref.watch(workRepositoryProvider).writtenToday(),
);
final writtenOnProvider = FutureProvider.autoDispose
    .family<TodayEntries, DateTime>(
      (ref, day) => ref.watch(workRepositoryProvider).writtenOn(day),
    );
final myWorkProvider = FutureProvider.family<List<WorkEntry>, int>(
  (ref, id) => ref.watch(workRepositoryProvider).myWork(id),
);

typedef WorkerRange = ({int workerId, DateTime from, DateTime to});

final workerEntriesProvider =
    FutureProvider.family<List<WorkEntry>, WorkerRange>(
      (ref, r) => ref
          .watch(workRepositoryProvider)
          .workerEntries(r.workerId, r.from, r.to),
    );

/// Ish yozuvi ro'yxatlarini qayta o'qitadi: yozuv qo'shilganda va navbat
/// o'zgarganda (yuborildi, rad etildi, o'chirildi).
void refreshWorkLists(Ref ref) {
  ref.invalidate(departmentDayProvider);
  ref.invalidate(departmentEntriesProvider);
  ref.invalidate(allDepartmentDaysProvider);
  ref.invalidate(stockChainProvider);
  ref.invalidate(writtenTodayProvider);
  ref.invalidate(workerEntriesProvider);
  ref.invalidate(myWorkProvider);
  ref.invalidate(writtenOnProvider);
  // Oylik va zakaz progressi shu yozuvlardan hisoblanadi.
  ref.invalidate(salaryReportProvider);
  ref.invalidate(mySalaryProvider);
  ref.invalidate(ordersProvider);
  ref.invalidate(orderProvider);
}

/// Navbatda turgan (serverga hali yetmagan) ish yozuvi amali.
bool isPendingWorkOp(OutboxData op) =>
    op.status == 'kutmoqda' &&
    op.method == 'POST' &&
    op.path == '/ish-yozuvlari';

/// Navbatdagi ish yozuvlari ([WorkEntry.pending], id — manfiy `-seq`, sana —
/// bugun: server sanani yuborilgan kuni qo'yadi). Rad etilganlar va uuid'i
/// server qatorlarida bor (allaqachon yetib borgan) yozuvlar olinmaydi.
List<WorkEntry> pendingWorkEntries(
  Iterable<OutboxData> outbox, {
  required DateTime today,
  Set<String> serverUuids = const {},
  int? writerId,
}) => [
  for (final op in outbox)
    if (isPendingWorkOp(op) && op.body != null)
      if (jsonDecode(op.body!) case final Map<String, dynamic> j
          when !serverUuids.contains(j['uuid']))
        WorkEntry(
          id: -op.seq,
          date: today,
          workerId: asInt(j['ishchi_id']) ?? 0,
          departmentId: asInt(j['bolim_id']) ?? 0,
          modelId: asInt(j['model_id']) ?? 0,
          typeId: asInt(j['tur_id']) ?? 0,
          colorId: asInt(j['rang_id']),
          sizeId: asInt(j['razmer_id']),
          quantity: asInt(j['soni']) ?? 0,
          recordedAt: DateTime.fromMillisecondsSinceEpoch(op.createdAt),
          note: j['izoh']?.toString(),
          orderId: asInt(j['buyurtma_id']),
          writerId: writerId,
          pending: true,
        ),
];

/// Server yozuvlari va navbatdagilar (eng yangisi tepada).
List<WorkEntry> mergePendingEntries(
  Iterable<WorkEntry> server,
  Iterable<WorkEntry> pending,
) => [...pending.toList().reversed, ...server];

/// Bo'limning bugungi hisobiga navbatdagi yozuvlar qo'shiladi: ishchi soniga
/// va jamiga. Ro'yxatda yo'q ishchi ismi ([names]) ma'lum bo'lsa qo'shiladi.
/// Navbatdagi yozuvi bor qatorda [WorkerDay.last] — o'sha yozuv (pending).
DepartmentDay departmentDayWithPending(
  DepartmentDay day,
  Iterable<WorkEntry> pending, {
  Map<int, String> names = const {},
}) {
  final extra = <int, int>{};
  final last = <int, WorkEntry>{};
  for (final e in pending) {
    if (e.departmentId != day.department.id) continue;
    extra.update(e.workerId, (q) => q + e.quantity, ifAbsent: () => e.quantity);
    last[e.workerId] = e;
  }
  if (extra.isEmpty) return day;
  final listed = {for (final w in day.workers) w.worker.id};
  return DepartmentDay(
    department: day.department,
    total: extra.values.fold(day.total, (a, q) => a + q),
    workers: [
      for (final w in day.workers)
        if (extra[w.worker.id] case final q?)
          WorkerDay(
            worker: w.worker,
            quantity: w.quantity + q,
            last: last[w.worker.id],
          )
        else
          w,
      for (final id in extra.keys)
        if (!listed.contains(id) && (names[id]?.isNotEmpty ?? false))
          WorkerDay(
            worker: Worker(
              id: id,
              fio: names[id]!,
              departmentId: day.department.id,
            ),
            quantity: extra[id]!,
            last: last[id],
          ),
    ]..sort((a, b) => b.quantity.compareTo(a.quantity)),
  );
}
