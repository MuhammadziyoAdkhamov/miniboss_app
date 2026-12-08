import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utils/format.dart';
import '../../xarajat/data/expense_repository.dart';
import '../../xarajat/domain/expense_models.dart';

enum FinanceKind { sale, fabric, salary, purchase }

class FinanceEntry {
  const FinanceEntry({
    required this.date,
    required this.title,
    required this.amount,
    required this.income,
    this.kind = FinanceKind.purchase,
    this.pieces,
  });
  final DateTime date;
  final String title;
  final Decimal amount;
  final bool income;
  final FinanceKind kind;

  /// Sotuv qatori: shu kuni necha dona sotildi.
  final int? pieces;
}

class SaleDay {
  const SaleDay(this.date, this.pieces, this.sum);
  final DateTime date;
  final int pieces;
  final Decimal sum;
}

class NamedTotal {
  const NamedTotal(this.name, this.pieces, this.sum);
  final String name;
  final int pieces;
  final Decimal sum;
}

class FinanceSummary {
  FinanceSummary({
    Decimal? income,
    Decimal? fabricCost,
    Decimal? salaryPaid,
    Decimal? purchases,
    Decimal? debt,
    this.entries = const [],
    this.salesPieces = 0,
    this.salesDaily = const [],
    this.topCustomers = const [],
    this.unpricedSales = 0,
  }) : income = income ?? Decimal.zero,
       fabricCost = fabricCost ?? Decimal.zero,
       salaryPaid = salaryPaid ?? Decimal.zero,
       purchases = purchases ?? Decimal.zero,
       debt = debt ?? Decimal.zero;
  final Decimal income;
  final Decimal fabricCost;
  final Decimal salaryPaid;

  /// Bozorlik (/xarajatlar): bekor qilinmaganlari yig'indisi.
  final Decimal purchases;
  final Decimal debt;
  final List<FinanceEntry> entries;
  final int salesPieces;
  final List<SaleDay> salesDaily;
  final List<NamedTotal> topCustomers;

  /// Narxi qo'yilmagan sotuvlar soni — tushumga kirmagan.
  final int unpricedSales;

  Decimal get expense => fabricCost + salaryPaid + purchases;
  Decimal get profit => income - expense;
}

typedef FinanceRange = ({DateTime from, DateTime to});

/// Moliya davri → /xarajatlar `davr_turi` va `sana`.
({ExpensePeriod period, DateTime day}) expenseQuery(
  FinancePeriod p,
  FinanceRange r,
) => switch (p) {
  FinancePeriod.today ||
  FinancePeriod.yesterday ||
  FinancePeriod.specificDate => (period: ExpensePeriod.day, day: r.from),
  FinancePeriod.week => (period: ExpensePeriod.week, day: r.to),
  FinancePeriod.month => (period: ExpensePeriod.month, day: r.to),
  FinancePeriod.year => (period: ExpensePeriod.year, day: r.to),
};

class FinanceRepository {
  FinanceRepository(this._ref);
  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<FinanceSummary> load(FinanceRange r, FinancePeriod period) => apiCall(
    () async {
      final q = {'dan': apiDate(r.from), 'gacha': apiDate(r.to)};
      final sales =
          (await _dio.get('/hisobotlar/sotuv', queryParameters: q)).data
              as Map<String, dynamic>;
      final fabric =
          (await _dio.get('/hisobotlar/mato', queryParameters: q)).data
              as Map<String, dynamic>;
      final moves = asRows(
        (await _dio.get(
          '/ombor/mato-harakatlari',
          queryParameters: {...q, 'harakat_turi': 'kirim', 'limit': 500},
        )).data,
      );
      final pays = asRows((await _dio.get('/oylik/tolovlar')).data);
      final debts = asRows(
        (await _dio.get(
          '/qarzlar',
          queryParameters: {'faqat_qarzdorlar': true},
        )).data,
      );
      final eq = expenseQuery(period, r);
      var bought = const <Expense>[];
      try {
        bought = await ApiExpenseRepository.fetch(_dio, eq.period, eq.day);
      } on DioException catch (e) {
        // Bozorlik bo'limi serverda hali bo'lmasa, qolgan hisobot ishlayveradi.
        if (e.response?.statusCode != 404) rethrow;
      }
      final purchases = [
        for (final e in bought)
          if (!e.cancelled && !e.date.isBefore(r.from) && !e.date.isAfter(r.to))
            e,
      ];

      final names = {
        for (final m in asRows(fabric['matolar']))
          asInt(m['mato_id']): m['nomi']?.toString() ?? '',
      };
      final entries = <FinanceEntry>[
        for (final d in asRows(sales['kunlik']))
          FinanceEntry(
            date: parseDay(d['sana'].toString()),
            title: '',
            amount: dec(d['summa']),
            income: true,
            kind: FinanceKind.sale,
            pieces: asInt(d['dona']) ?? 0,
          ),
        for (final m in moves)
          if (m['jami_summa'] != null)
            FinanceEntry(
              date: parseDay(m['sana'].toString()),
              title: names[asInt(m['mato_id'])] ?? '',
              amount: dec(m['jami_summa']),
              income: false,
              kind: FinanceKind.fabric,
            ),
      ];

      var salary = Decimal.zero;
      for (final p in pays) {
        final at = parseUtc(p['tolangan_vaqt'].toString());
        final day = DateTime(at.year, at.month, at.day);
        if (day.isBefore(r.from) || day.isAfter(r.to)) continue;
        final sum = dec(p['summa']);
        salary += sum;
        entries.add(
          FinanceEntry(
            date: day,
            title: p['tolov_turi']?.toString() ?? '',
            amount: sum,
            income: false,
            kind: FinanceKind.salary,
          ),
        );
      }
      for (final e in purchases) {
        entries.add(
          FinanceEntry(
            date: e.date,
            title: e.name,
            amount: e.amount,
            income: false,
          ),
        );
      }
      entries.sort((a, b) => b.date.compareTo(a.date));

      return FinanceSummary(
        income: dec(sales['jami_summa']),
        fabricCost: dec(fabric['jami_kirim_summa']),
        salaryPaid: salary,
        purchases: expenseTotal(purchases),
        debt: debts.fold<Decimal>(Decimal.zero, (a, e) => a + dec(e['qarz'])),
        entries: entries,
        salesPieces: asInt(sales['jami_dona']) ?? 0,
        unpricedSales: asInt(sales['narxsiz_sotuvlar']) ?? 0,
        salesDaily: [
          for (final d in asRows(sales['kunlik']))
            SaleDay(
              parseDay(d['sana'].toString()),
              asInt(d['dona']) ?? 0,
              dec(d['summa']),
            ),
        ],
        topCustomers: [
          for (final c in asRows(sales['mijozlar']))
            NamedTotal(
              c['nomi']?.toString() ?? '',
              asInt(c['dona']) ?? 0,
              dec(c['summa']),
            ),
        ]..sort((a, b) => b.sum.compareTo(a.sum)),
      );
    },
  );
}

final financeRepositoryProvider = Provider((ref) => FinanceRepository(ref));

enum FinancePeriod { today, yesterday, specificDate, week, month, year }

class FinancePeriodNotifier extends Notifier<FinancePeriod> {
  @override
  FinancePeriod build() => FinancePeriod.week;
  void set(FinancePeriod p) => state = p;
}

final financePeriodProvider =
    NotifierProvider<FinancePeriodNotifier, FinancePeriod>(
      FinancePeriodNotifier.new,
    );

class FinanceSelectedDateNotifier extends Notifier<DateTime> {
  @override
  DateTime build() => tashkentToday();

  void set(DateTime date) => state = DateTime(date.year, date.month, date.day);
}

final financeSelectedDateProvider =
    NotifierProvider<FinanceSelectedDateNotifier, DateTime>(
      FinanceSelectedDateNotifier.new,
    );

FinanceRange financeRange(FinancePeriod p, {DateTime? selectedDate}) {
  final today = tashkentToday();
  final selected = selectedDate ?? today;
  final selectedDay = DateTime(selected.year, selected.month, selected.day);
  return switch (p) {
    FinancePeriod.today => (from: today, to: today),
    FinancePeriod.yesterday => (
      from: today.subtract(const Duration(days: 1)),
      to: today.subtract(const Duration(days: 1)),
    ),
    FinancePeriod.specificDate => (from: selectedDay, to: selectedDay),
    FinancePeriod.week => (
      from: today.subtract(const Duration(days: 6)),
      to: today,
    ),
    FinancePeriod.month => (from: DateTime(today.year, today.month), to: today),
    FinancePeriod.year => (from: DateTime(today.year), to: today),
  };
}

final financeProvider = FutureProvider.autoDispose<FinanceSummary>((ref) async {
  if (!ref.watch(apiModeProvider)) return FinanceSummary();
  final period = ref.watch(financePeriodProvider);
  final selectedDate = ref.watch(financeSelectedDateProvider);
  final r = financeRange(period, selectedDate: selectedDate);
  return ref.watch(financeRepositoryProvider).load(r, period);
});
