import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/sync/offline_writer.dart';
import '../../../core/utils/format.dart';
import '../../../data/demo/demo_deps.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/expense_models.dart';

abstract class ExpenseRepository {
  Future<List<Expense>> list(ExpensePeriod period);

  /// Internet bo'lmasa navbatga tushadi ([QueuedWrite]); uuid takrorni to'sadi.
  Future<void> add({
    required String name,
    required Decimal amount,
    String? note,
    int? branchId,
    ExpenseKind kind = ExpenseKind.other,
    Decimal? usd,
    Decimal? rate,
  });

  /// Faqat bos: xato yozilgan xarajatni sabab bilan bekor qiladi.
  Future<void> cancel(int id, String reason);
}

bool _inPeriod(DateTime d, ExpensePeriod p, DateTime today) => switch (p) {
  ExpensePeriod.day => d == today,
  ExpensePeriod.week => !d.isBefore(today.subtract(const Duration(days: 6))),
  ExpensePeriod.month => d.year == today.year && d.month == today.month,
  ExpensePeriod.year => d.year == today.year,
};

class DemoExpenseRepository implements ExpenseRepository {
  DemoExpenseRepository(this._d);
  final DemoDeps _d;

  @override
  Future<List<Expense>> list(ExpensePeriod period) async {
    final today = tashkentToday();
    return _d.store.expenses.reversed
        .where((e) => _inPeriod(e.date, period, today))
        .toList();
  }

  @override
  Future<void> add({
    required String name,
    required Decimal amount,
    String? note,
    int? branchId,
    ExpenseKind kind = ExpenseKind.other,
    Decimal? usd,
    Decimal? rate,
  }) async {
    _d.store.expenses.add(
      Expense(
        id: _d.store.nextId(),
        name: name.trim(),
        amount: amount,
        date: tashkentToday(),
        note: note,
        branchId: branchId,
        kind: kind,
        currency: usd == null ? 'UZS' : 'USD',
        originalAmount: usd,
        rate: rate,
      ),
    );
    _d.notify();
  }

  @override
  Future<void> cancel(int id, String reason) async {
    final i = _d.store.expenses.indexWhere((e) => e.id == id);
    if (i < 0) return;
    final e = _d.store.expenses[i];
    _d.store.expenses[i] = Expense(
      id: e.id,
      name: e.name,
      amount: e.amount,
      date: e.date,
      note: reason,
      branchId: e.branchId,
      cancelled: true,
    );
    _d.notify();
  }
}

/// Server: GET/POST /xarajatlar, POST /xarajatlar/{id}/bekor.
/// Javob maydonlari spetsifikatsiyada (docs/openapi.json) hali yo'q —
/// BACKEND_JAVOB.md dagi nomlar bo'yicha ehtiyotkor o'qiladi.
class ApiExpenseRepository implements ExpenseRepository {
  ApiExpenseRepository(this._ref);
  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  static List<Map<String, dynamic>> _rows(Object? data) => switch (data) {
    final Map<String, dynamic> m => asRows(m['xarajatlar'] ?? m['items']),
    _ => asRows(data),
  };

  static DateTime _date(Map<String, dynamic> j) {
    final day = j['sana']?.toString();
    if (day != null && day.length >= 10) return parseDay(day.substring(0, 10));
    final at = (j['yaratilgan_vaqt'] ?? j['yaratilgan'])?.toString();
    if (at == null) return tashkentToday();
    final t = parseUtc(at);
    return DateTime(t.year, t.month, t.day);
  }

  @override
  Future<List<Expense>> list(ExpensePeriod period) =>
      apiCall(() => fetch(_dio, period, tashkentToday()));

  /// GET /xarajatlar: [day] kuni tushadigan davr (kunlik/haftalik/oylik/yillik).
  /// Moliya hisobotida ham shu o'qish ishlatiladi.
  static Future<List<Expense>> fetch(
    Dio dio,
    ExpensePeriod period,
    DateTime day,
  ) async {
    // Server bir so'rovda ko'pi bilan 500 ta beradi (sukut 100): oy/yil
    // xarajati kesilib qolmasligi uchun sahifalab olinadi.
    const page = 500;
    final rows = <Map<String, dynamic>>[];
    for (var offset = 0; ; offset += page) {
      final res = await dio.get(
        '/xarajatlar',
        queryParameters: {
          'davr_turi': period.api,
          'sana': apiDate(day),
          'limit': page,
          'offset': offset,
        },
      );
      final batch = _rows(res.data);
      rows.addAll(batch);
      if (batch.length < page) break;
    }
    return [
      for (final j in rows)
        Expense(
          id: asInt(j['id']) ?? 0,
          name: j['nomi']?.toString() ?? '',
          amount: dec(j['summa']),
          date: _date(j),
          note: j['izoh']?.toString(),
          branchId: asInt(j['filial_id']),
          kind: ExpenseKind.parse(j['tur']),
          currency: j['valyuta']?.toString() ?? 'UZS',
          originalAmount: j['summa_asl'] == null ? null : dec(j['summa_asl']),
          rate: j['kurs'] == null ? null : dec(j['kurs']),
          qty: switch (j['miqdor']) {
            null => null,
            final m => '$m ${j['olchov'] ?? ''}'.trim(),
          },
          createdAt: switch ((j['yaratilgan_vaqt'] ?? j['yaratilgan'])
              ?.toString()) {
            final at? => DateTime.tryParse(at) == null ? null : parseUtc(at),
            null => null,
          },
          cancelled:
              j['bekor'] == true ||
              j['bekor_qilingan'] == true ||
              j['holat']?.toString() == 'bekor',
        ),
    ]..sort((a, b) => b.date.compareTo(a.date));
  }

  @override
  Future<void> add({
    required String name,
    required Decimal amount,
    String? note,
    int? branchId,
    ExpenseKind kind = ExpenseKind.other,
    Decimal? usd,
    Decimal? rate,
  }) async {
    final r = await _ref.read(offlineWriterProvider).send(
      'POST',
      '/xarajatlar',
      {
        'uuid': const Uuid().v4(),
        'nomi': name.trim(),
        'summa': amount.toString(),
        'filial_id': ?branchId,
        'tur': kind.api,
        // Dollarda kiritilsa: server summa = summa_asl × kurs (so'm) qiladi.
        if (usd != null && rate != null) ...{
          'valyuta': 'USD',
          'summa_asl': usd.toString(),
          'kurs': rate.toString(),
        },
        if (note != null && note.trim().isNotEmpty) 'izoh': note.trim(),
      },
    );
    _ref.invalidate(expensesProvider);
    if (r is Queued) throw const QueuedWrite();
  }

  @override
  Future<void> cancel(int id, String reason) => apiCall(() async {
    await _dio.post('/xarajatlar/$id/bekor', data: {'sabab': reason.trim()});
    _ref.invalidate(expensesProvider);
  });
}

final expenseRepositoryProvider = Provider<ExpenseRepository>(
  (ref) => ref.watch(apiModeProvider)
      ? ApiExpenseRepository(ref)
      : DemoExpenseRepository(demoDeps(ref)),
);

final expensesProvider = FutureProvider.family<List<Expense>, ExpensePeriod>(
  (ref, p) async {
    final all = await ref.watch(expenseRepositoryProvider).list(p);
    final auth = ref.watch(authProvider);
    final branch = auth is AuthLoggedIn ? auth.user.branch : null;
    final role = auth is AuthLoggedIn ? auth.user.role : null;
    if (role == Role.bos || role == Role.admin || role == null) return all;
    if (branch == null) return all.where((e) => e.branchId == null).toList();
    return [
      for (final e in all)
        if (e.branchId == null || e.branchId == branch) e,
    ];
  },
);
