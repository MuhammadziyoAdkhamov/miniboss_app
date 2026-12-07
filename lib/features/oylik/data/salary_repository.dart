import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utils/format.dart';
import '../../../data/demo/demo_deps.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/salary_models.dart';

class MySalary {
  const MySalary({required this.period, required this.row});
  final SalaryPeriod period;
  final SalaryRow row;
}

abstract class SalaryRepository {
  Future<List<SalaryPeriod>> periods();
  Future<SalaryReport> report(int periodId);
  Future<List<MySalary>> mine(int workerId);
  Future<void> setBonusPenalty(
    int periodId,
    int rowId, {
    Decimal? bonus,
    Decimal? penalty,
  });
  Future<void> pay(int periodId, int rowId, Decimal amount);
  Future<void> setClosed(int periodId, bool closed);
}

class DemoSalaryRepository implements SalaryRepository {
  DemoSalaryRepository(this._d);
  final DemoDeps _d;

  bool _inPeriod(SalaryPeriod p, DateTime d) =>
      !d.isBefore(p.start) && !d.isAfter(p.end);

  /// Bugun tushadigan 15 kunlik davr (1–15 yoki 16–oy oxiri) yo'q bo'lsa — ochiladi;
  /// belgilangan oylikli xodimlar (sotuvchi) oxirgi davrdan ko'chiriladi.
  void _ensureCurrentPeriod() {
    final today = tashkentToday();
    final periods = _d.store.periods;
    if (periods.any((p) => _inPeriod(p, today))) return;
    final first = today.day <= 15;
    final period = SalaryPeriod(
      id: _d.store.nextId(),
      start: DateTime(today.year, today.month, first ? 1 : 16),
      end: first
          ? DateTime(today.year, today.month, 15)
          : DateTime(today.year, today.month + 1, 0),
      closed: false,
    );
    final last = periods.isEmpty
        ? null
        : periods.reduce((a, b) => a.start.isAfter(b.start) ? a : b);
    _d.store.salaryRows[period.id] = [
      for (final r in _d.store.salaryRows[last?.id] ?? const <SalaryRow>[])
        if (r.fixed)
          SalaryRow(
            id: _d.store.nextId(),
            workerId: r.workerId,
            fio: r.fio,
            fixed: true,
            pieces: 0,
            earned: r.earned,
            bonus: Decimal.zero,
            penalty: Decimal.zero,
            paid: Decimal.zero,
          ),
    ];
    periods.add(period);
  }

  /// Davrda ishi yozilgan har bir ishchi oylik ro'yxatida bo'lsin.
  List<SalaryRow> _rows(SalaryPeriod p) {
    final rows = _d.store.salaryRows.putIfAbsent(p.id, () => []);
    final known = {for (final r in rows) r.workerId};
    for (final w in _d.store.workers) {
      if (known.contains(w.id)) continue;
      if (_d.store.entries.any(
        (e) => e.workerId == w.id && _inPeriod(p, e.date),
      )) {
        rows.add(
          SalaryRow(
            id: _d.store.nextId(),
            workerId: w.id,
            fio: w.fio,
            fixed: false,
            pieces: 0,
            earned: Decimal.zero,
            bonus: Decimal.zero,
            penalty: Decimal.zero,
            paid: Decimal.zero,
          ),
        );
      }
    }
    return rows;
  }

  /// Yangi davr birinchi turadi.
  @override
  Future<List<SalaryPeriod>> periods() async {
    _ensureCurrentPeriod();
    return [..._d.store.periods]..sort((a, b) => b.start.compareTo(a.start));
  }

  /// Donabay ishchi uchun dona va summa davrdagi yozuvlardan hisoblanadi.
  SalaryRow _calc(SalaryPeriod p, SalaryRow r) {
    if (r.fixed) return r;
    final work = _d.store.entries.where(
      (e) => e.workerId == r.workerId && _inPeriod(p, e.date),
    );
    var pieces = 0;
    var earned = Decimal.zero;
    for (final e in work) {
      pieces += e.quantity;
      earned +=
          (_d.store.catalog.rate(e.modelId) ?? Decimal.zero) *
          Decimal.fromInt(e.quantity);
    }
    return r.copyWith(pieces: pieces, earned: earned);
  }

  @override
  Future<SalaryReport> report(int periodId) async {
    _ensureCurrentPeriod();
    final p = _d.store.periods.where((p) => p.id == periodId).firstOrNull;
    if (p == null) throw const ApiException(status: 404);
    return SalaryReport(
      period: p,
      rows: [for (final r in _rows(p)) _calc(p, r)],
    );
  }

  @override
  Future<List<MySalary>> mine(int workerId) async => [
    for (final p in await periods())
      for (final r in _rows(p))
        if (r.workerId == workerId) MySalary(period: p, row: _calc(p, r)),
  ];

  void _edit(int periodId, int rowId, SalaryRow Function(SalaryRow) f) {
    final rows = _d.store.salaryRows[periodId] ?? const <SalaryRow>[];
    final i = rows.indexWhere((r) => r.id == rowId);
    if (i < 0) throw const ApiException(status: 404);
    rows[i] = f(rows[i]);
    _d.notify();
  }

  @override
  Future<void> setBonusPenalty(
    int periodId,
    int rowId, {
    Decimal? bonus,
    Decimal? penalty,
  }) async {
    if (_d.store.periods.where((e) => e.id == periodId).firstOrNull?.closed ??
        true) {
      throw const ApiException(
        status: 400,
        detail: 'Давр ёпиқ: бонус ва жаримани ўзгартириб бўлмайди',
      );
    }
    _edit(periodId, rowId, (r) => r.copyWith(bonus: bonus, penalty: penalty));
  }

  @override
  Future<void> pay(int periodId, int rowId, Decimal amount) async {
    if (amount <= Decimal.zero) {
      throw const ApiException(
        status: 400,
        detail: 'Тўлов 0 дан катта бўлиши керак',
      );
    }
    final period = _d.store.periods.where((p) => p.id == periodId).firstOrNull;
    final row = (_d.store.salaryRows[periodId] ?? const <SalaryRow>[])
        .where((r) => r.id == rowId)
        .firstOrNull;
    if (period == null || row == null) {
      throw const ApiException(status: 404);
    }
    if (amount > _calc(period, row).balance) {
      throw const ApiException(
        status: 400,
        detail: 'Тўлов қолдиқ суммадан ошмаслиги керак',
      );
    }
    _edit(periodId, rowId, (r) => r.copyWith(paid: r.paid + amount));
  }

  @override
  Future<void> setClosed(int periodId, bool closed) async {
    final i = _d.store.periods.indexWhere((p) => p.id == periodId);
    _d.store.periods[i] = _d.store.periods[i].copyWith(closed: closed);
    _d.notify();
  }
}

/// Hali ochilmagan 15 kunlik davrlar (1–15 va 16–oy oxiri): oxirgi mavjud
/// davrdan keyingi kundan bugungacha, hech biri bo'lmasa — bugungi davr.
/// Ilova bir necha kun ochilmay qolsa ham davrlar tushib qolmaydi.
List<({DateTime start, DateTime end})> missingPeriods(
  List<SalaryPeriod> existing,
  DateTime today,
) {
  DateTime endOf(DateTime d) => d.day <= 15
      ? DateTime(d.year, d.month, 15)
      : DateTime(d.year, d.month + 1, 0);
  var start = existing.isEmpty
      ? DateTime(today.year, today.month, today.day <= 15 ? 1 : 16)
      : existing
            .map((p) => p.end)
            .reduce((a, b) => a.isAfter(b) ? a : b)
            .add(const Duration(days: 1));
  start = DateTime(start.year, start.month, start.day);
  final out = <({DateTime start, DateTime end})>[];
  while (!start.isAfter(today) && out.length < 24) {
    final end = endOf(start);
    out.add((start: start, end: end));
    start = DateTime(end.year, end.month, end.day + 1);
  }
  return out;
}

/// Server: /oylik/davrlar, /oylik/hisoblar, /oylik/tolovlar, /men/oylik.
class ApiSalaryRepository implements SalaryRepository {
  ApiSalaryRepository(this._ref);
  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  void _refresh() {
    _ref.invalidate(periodsProvider);
    _ref.invalidate(salaryReportProvider);
    _ref.invalidate(mySalaryProvider);
  }

  static SalaryPeriod _period(Map<String, dynamic> j) => SalaryPeriod(
    id: asInt(j['id'] ?? j['davr_id']) ?? 0,
    start: parseDay(j['boshlanish'].toString()),
    end: parseDay(j['tugash'].toString()),
    closed: j['holat'] == 'yopiq',
  );

  /// [fixedByDefault] — `hisob_turi` kelmasa (masalan /men/oylik —
  /// MeningOyligim'da bu maydon yo'q) belgilangan oylik shu bilan aniqlanadi.
  static SalaryRow _row(
    Map<String, dynamic> j, {
    bool fixedByDefault = false,
  }) => SalaryRow(
    id: asInt(j['hisob_id'] ?? j['davr_id']) ?? 0,
    workerId: asInt(j['ishchi_id']) ?? 0,
    fio: j['fio']?.toString() ?? '',
    fixed: j['hisob_turi'] == null
        ? fixedByDefault
        : j['hisob_turi'] == 'belgilangan',
    pieces: asInt(j['jami_soni']) ?? 0,
    earned: dec(j['hisoblangan']),
    bonus: dec(j['bonus']),
    penalty: dec(j['jarima']),
    paid: dec(j['tolangan']),
  );

  /// Bugungi 15 kunlik davr yo'q bo'lsa, boshliq uchun ochib qo'yiladi (boshqa rollarda server rad etadi).
  @override
  Future<List<SalaryPeriod>> periods() => apiCall(() async {
    Future<List<SalaryPeriod>> load() async => [
      for (final j in asRows((await _dio.get('/oylik/davrlar')).data))
        _period(j),
    ]..sort((a, b) => b.start.compareTo(a.start));
    final list = await load();
    final missing = missingPeriods(list, tashkentToday());
    if (missing.isEmpty) return list;
    try {
      for (final p in missing) {
        await _dio.post(
          '/oylik/davrlar',
          data: {'boshlanish': apiDate(p.start), 'tugash': apiDate(p.end)},
        );
      }
    } on DioException {
      // Boshqa rollarda server rad etadi: bor davrlar bilan ishlayveradi.
    }
    return load();
  });

  @override
  Future<SalaryReport> report(int periodId) => apiCall(() async {
    final j =
        (await _dio.get('/oylik/davrlar/$periodId')).data
            as Map<String, dynamic>;
    return SalaryReport(
      period: _period(j['davr'] as Map<String, dynamic>),
      rows: [for (final r in asRows(j['qatorlar'])) _row(r)],
      unpriced: asInt(j['narxsiz_yozuvlar']) ?? 0,
    );
  });

  @override
  Future<List<MySalary>> mine(int workerId) => apiCall(() async {
    // Sotuvchi — belgilangan oylikda; tikuvchi — donabay.
    final auth = _ref.read(authProvider);
    final fixed = auth is AuthLoggedIn && auth.user.role == Role.sotuvchi;
    return [
      for (final j in asRows((await _dio.get('/men/oylik')).data))
        MySalary(
          period: _period(j),
          row: _row({...j, 'ishchi_id': workerId}, fixedByDefault: fixed),
        ),
    ];
  });

  @override
  Future<void> setBonusPenalty(
    int periodId,
    int rowId, {
    Decimal? bonus,
    Decimal? penalty,
  }) => apiCall(() async {
    await _dio.put(
      '/oylik/hisoblar/$rowId',
      data: {
        if (bonus != null) 'bonus': bonus.toString(),
        if (penalty != null) 'jarima': penalty.toString(),
      },
    );
    _refresh();
  });

  @override
  Future<void> pay(int periodId, int rowId, Decimal amount) =>
      apiCall(() async {
        final row = (await report(periodId)).rows
            .where((r) => r.id == rowId)
            .firstOrNull;
        if (row == null) throw const ApiException(status: 404);
        await _dio.post(
          '/oylik/tolovlar',
          data: {
            'davr_id': periodId,
            'ishchi_id': row.workerId,
            'summa': amount.toString(),
            'tolov_turi': 'oylik',
          },
        );
        _refresh();
      });

  @override
  Future<void> setClosed(int periodId, bool closed) => apiCall(() async {
    await _dio.put('/oylik/davrlar/$periodId/${closed ? 'yopish' : 'ochish'}');
    _refresh();
  });
}

final salaryRepositoryProvider = Provider<SalaryRepository>(
  (ref) => ref.watch(apiModeProvider)
      ? ApiSalaryRepository(ref)
      : DemoSalaryRepository(demoDeps(ref)),
);
final periodsProvider = FutureProvider<List<SalaryPeriod>>(
  (ref) => ref.watch(salaryRepositoryProvider).periods(),
);
final salaryReportProvider = FutureProvider.family<SalaryReport, int>(
  (ref, id) => ref.watch(salaryRepositoryProvider).report(id),
);
final mySalaryProvider = FutureProvider.family<List<MySalary>, int>(
  (ref, id) => ref.watch(salaryRepositoryProvider).mine(id),
);
