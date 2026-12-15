import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utils/format.dart';
import '../../ish_yozish/data/work_repository.dart';
import '../../ish_yozish/domain/work_models.dart';
import '../../xarajat/data/expense_repository.dart';
import '../../xarajat/domain/expense_models.dart';
import '../domain/cost_engine.dart';
import 'profit_provider.dart';

enum FinanceKind { sale, fabric, salary, purchase }

/// Moliya hisobotining serverdan alohida so'rov bilan olinadigan qismlari.
/// Bittasi xato bersa (masalan, HTTP 500), qolgani baribir ko'rsatiladi —
/// faqat shu qismga bog'liq son "—" bo'ladi.
enum FinancePart {
  /// /hisobotlar/sotuv — tushum, sotilgan dona.
  sales,

  /// /hisobotlar/mato — mato xaridi summasi.
  fabric,

  /// /ombor/mato-harakatlari — daftardagi mato kirimi qatorlari.
  fabricMoves,

  /// /oylik/tolovlar — to'langan oylik.
  salaryPayments,

  /// /qarzlar — mijozlar qarzi.
  debts,

  /// /xarajatlar — bozorlik.
  purchases,
}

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
    this.topModels = const [],
    this.unpricedSales = 0,
    this.labor,
    this.report,
    this.missing = const {},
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

  /// Davrda eng ko'p sotilgan modellar (summa bo'yicha).
  final List<NamedTotal> topModels;

  /// Narxi qo'yilmagan sotuvlar soni — tushumga kirmagan.
  final int unpricedSales;

  /// Shu davrda qilingan ish haqi (har yozuvning server summasi, "Jarayonda"
  /// ishsiz). Oylik qachon to'lanishidan qat'i nazar, ish qilingan kunga
  /// tushadi — foyda shunda aniq bo'ladi. Null — hisoblab bo'lmadi.
  final Decimal? labor;

  /// Chiqimdagi ish haqi: qilingan ish, bo'lmasa to'langan oylik.
  Decimal get laborCost => labor ?? salaryPaid;

  /// Aniq hisob (sotilganlar tannarxi bilan). Bo'lmasa — eski taxminiy usul.
  final ProfitReport? report;

  /// Serverdan kelmagan (xato bergan) qismlar. Bo'sh — hammasi keldi.
  final Set<FinancePart> missing;

  bool lacks(FinancePart p) => missing.contains(p);

  /// Ish haqi qismi noma'lum: qilingan ish hisoblanmadi va to'langan oylik
  /// ham kelmadi.
  bool get _laborUnknown => labor == null && lacks(FinancePart.salaryPayments);

  /// Chiqimni hisoblash uchun kerak bo'lib, kelmagan qismlar. Aniq hisob
  /// ([report]) serverda alohida hisoblanadi — unga bu qismlar kerak emas.
  Set<FinancePart> get expenseMissing => report != null
      ? const {}
      : {
          if (lacks(FinancePart.fabric)) FinancePart.fabric,
          if (lacks(FinancePart.purchases)) FinancePart.purchases,
          if (_laborUnknown) FinancePart.salaryPayments,
        };

  /// Foydani hisoblash uchun kerak bo'lib, kelmagan qismlar.
  Set<FinancePart> get profitMissing => report != null
      ? const {}
      : {if (lacks(FinancePart.sales)) FinancePart.sales, ...expenseMissing};

  /// Pul oqimi uchun kerak bo'lib, kelmagan qismlar.
  Set<FinancePart> get cashMissing => {
    for (final p in const [
      FinancePart.sales,
      FinancePart.fabric,
      FinancePart.salaryPayments,
      FinancePart.purchases,
    ])
      if (lacks(p)) p,
  };

  /// Biror qism kelmagan bo'lsa — null (noto'g'ri son ko'rsatilmaydi).
  Decimal? get incomeOrNull => lacks(FinancePart.sales) ? null : income;
  Decimal? get expenseOrNull => expenseMissing.isEmpty ? expense : null;
  Decimal? get profitOrNull => profitMissing.isEmpty ? profit : null;
  Decimal? get cashNetOrNull => cashMissing.isEmpty ? cashNet : null;
  Decimal? get debtOrNull => lacks(FinancePart.debts) ? null : debt;
  int? get salesPiecesOrNull => lacks(FinancePart.sales) ? null : salesPieces;

  /// Foydadan ayriladigan chiqim: sotilganlar tannarxi + xarajatlar + brak.
  /// Mato xaridi va oylik to'lovi bu yerga emas, pul oqimiga kiradi.
  Decimal get expense => switch (report) {
    final r? => r.costOfSales + r.expenses + r.defects,
    null => fabricCost + laborCost + purchases,
  };

  /// Kassadan chiqqan pul: mato xaridi + to'langan oylik + xarajatlar.
  Decimal get cashOut => fabricCost + salaryPaid + purchases;

  /// Pul oqimi: tushum − kassadan chiqqan pul.
  Decimal get cashNet => income - cashOut;

  FinanceSummary withReport(ProfitReport? report) => FinanceSummary(
    income: income,
    fabricCost: fabricCost,
    salaryPaid: salaryPaid,
    purchases: purchases,
    debt: debt,
    entries: entries,
    salesPieces: salesPieces,
    salesDaily: salesDaily,
    topCustomers: topCustomers,
    topModels: topModels,
    unpricedSales: unpricedSales,
    labor: labor,
    report: report,
    missing: missing,
  );

  FinanceSummary withLabor(Decimal? labor) => FinanceSummary(
    income: income,
    fabricCost: fabricCost,
    salaryPaid: salaryPaid,
    purchases: purchases,
    debt: debt,
    entries: entries,
    salesPieces: salesPieces,
    salesDaily: salesDaily,
    topCustomers: topCustomers,
    topModels: topModels,
    unpricedSales: unpricedSales,
    labor: labor,
    report: report,
    missing: missing,
  );
  Decimal get profit => report?.profit ?? income - expense;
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
      // Har qism alohida: bittasi xato bersa, qolgani ko'rsatiladi.
      final errors = <FinancePart, (Object, StackTrace)>{};
      Future<T?> part<T>(FinancePart p, Future<T> Function() f) async {
        try {
          return await f();
        } on Object catch (e, st) {
          // Kutilmagan javob shakli (TypeError) ham shu qismni "yuklanmadi"
          // qiladi — logda ko'rinsin.
          debugPrint('Moliya: ${p.name} yuklanmadi: $e');
          errors[p] = (e, st);
          return null;
        }
      }

      final eq = expenseQuery(period, r);
      final (salesJ, fabricJ, movesJ, paysJ, debtsJ, boughtJ) = await (
        part(
          FinancePart.sales,
          () async =>
              (await _dio.get('/hisobotlar/sotuv', queryParameters: q)).data
                  as Map<String, dynamic>,
        ),
        part(
          FinancePart.fabric,
          () async =>
              (await _dio.get('/hisobotlar/mato', queryParameters: q)).data
                  as Map<String, dynamic>,
        ),
        part(
          FinancePart.fabricMoves,
          () async => asRows(
            (await _dio.get(
              '/ombor/mato-harakatlari',
              queryParameters: {...q, 'harakat_turi': 'kirim', 'limit': 500},
            )).data,
          ),
        ),
        part(
          FinancePart.salaryPayments,
          () async => asRows((await _dio.get('/oylik/tolovlar')).data),
        ),
        part(
          FinancePart.debts,
          () async => asRows(
            (await _dio.get(
              '/qarzlar',
              queryParameters: {'faqat_qarzdorlar': true},
            )).data,
          ),
        ),
        part(FinancePart.purchases, () async {
          try {
            return await ApiExpenseRepository.fetch(_dio, eq.period, eq.day);
          } on DioException catch (e) {
            // Bozorlik bo'limi serverda hali bo'lmasa — bo'sh (xato emas).
            if (e.response?.statusCode != 404) rethrow;
            return const <Expense>[];
          }
        }),
      ).wait;
      // Hech narsa kelmadi (internet yo'q, sessiya tugagan) — butun blok
      // xato. Bozorlik hisobga olinmaydi: u 404 da ham bo'sh qaytadi.
      if (errors.keys.toSet().containsAll(
        FinancePart.values.where((p) => p != FinancePart.purchases),
      )) {
        final (e, st) = errors.values.first;
        Error.throwWithStackTrace(e, st);
      }
      final sales = salesJ ?? const <String, dynamic>{};
      final fabric = fabricJ ?? const <String, dynamic>{};
      final moves = movesJ ?? const <Map<String, dynamic>>[];
      final pays = paysJ ?? const <Map<String, dynamic>>[];
      final debts = debtsJ ?? const <Map<String, dynamic>>[];
      final bought = boughtJ ?? const <Expense>[];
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
        topModels: [
          for (final m in asRows(sales['modellar']))
            NamedTotal(
              m['nomi']?.toString() ?? '',
              asInt(m['dona']) ?? 0,
              dec(m['summa']),
            ),
        ]..sort((a, b) => b.pieces.compareTo(a.pieces)),
        missing: errors.keys.toSet(),
      );
    },
  );

  /// Faqat sotuv jami (o'tgan davr bilan solishtirish uchun).
  Future<({Decimal income, int pieces})> salesTotals(
    FinanceRange r,
  ) => apiCall(() async {
    final j =
        (await _dio.get(
              '/hisobotlar/sotuv',
              queryParameters: {'dan': apiDate(r.from), 'gacha': apiDate(r.to)},
            )).data
            as Map<String, dynamic>;
    return (income: dec(j['jami_summa']), pieces: asInt(j['jami_dona']) ?? 0);
  });
}

final financeRepositoryProvider = Provider((ref) => FinanceRepository(ref));

enum FinancePeriod { today, yesterday, specificDate, week, month, year }

class FinancePeriodNotifier extends Notifier<FinancePeriod> {
  @override
  FinancePeriod build() => FinancePeriod.today;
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

/// Xuddi shuncha uzunlikdagi oldingi davr: bugun → kecha, 7 kun → undan
/// oldingi 7 kun, shu oy (1..N) → o'tgan oyning 1..N kuni.
FinanceRange previousRange(FinancePeriod p, FinanceRange r) {
  if (p == FinancePeriod.month) {
    final from = DateTime(r.from.year, r.from.month - 1);
    final last = DateTime(r.from.year, r.from.month, 0).day;
    return (
      from: from,
      to: DateTime(from.year, from.month, r.to.day > last ? last : r.to.day),
    );
  }
  if (p == FinancePeriod.year) {
    return (
      from: DateTime(r.from.year - 1),
      to: DateTime(r.to.year - 1, r.to.month, r.to.day),
    );
  }
  final days = r.to.difference(r.from).inDays + 1;
  return (
    from: DateTime(r.from.year, r.from.month, r.from.day - days),
    to: DateTime(r.to.year, r.to.month, r.to.day - days),
  );
}

/// Oldingi davr sotuvi (foiz o'zgarishi uchun). Xato bo'lsa — null.
final previousSalesProvider =
    FutureProvider.autoDispose<({Decimal income, int pieces})?>((ref) async {
      if (!ref.watch(apiModeProvider)) return null;
      final period = ref.watch(financePeriodProvider);
      final r = financeRange(
        period,
        selectedDate: ref.watch(financeSelectedDateProvider),
      );
      try {
        return await ref
            .watch(financeRepositoryProvider)
            .salesTotals(previousRange(period, r));
      } on Object {
        return null;
      }
    });

/// "+12%" / "−5%"; oldingi 0 bo'lsa — null (foiz ma'nosiz).
String? percentChange(num now, num before) {
  if (before == 0) return null;
  final pct = ((now - before) * 100 / before).round();
  return pct >= 0 ? '+$pct%' : '−${-pct}%';
}

final financeProvider = FutureProvider.autoDispose<FinanceSummary>((ref) async {
  if (!ref.watch(apiModeProvider)) return FinanceSummary();
  final period = ref.watch(financePeriodProvider);
  final selectedDate = ref.watch(financeSelectedDateProvider);
  final r = financeRange(period, selectedDate: selectedDate);
  final entries = ref.watch(allEntriesProvider.future);
  var summary = await ref.watch(financeRepositoryProvider).load(r, period);
  try {
    summary = summary.withLabor(laborCost(await entries, r));
  } on Object {
    // Yozuvlar olinmasa — to'langan oylik bilan.
  }
  try {
    summary = summary.withReport(
      await ref.watch(profitReportProvider(null).future),
    );
  } on Object {
    // Tannarx hisoblanmasa — eski usul (xarid + ish haqi) ko'rinadi.
  }
  return summary;
});

/// Davrdagi tugagan ish yozuvlari summasi. Summa kelmagan bo'lsa — null.
Decimal? laborCost(List<WorkEntry> entries, FinanceRange r) {
  var sum = Decimal.zero;
  var any = false;
  for (final e in entries) {
    if (e.inProgress || e.date.isBefore(r.from) || e.date.isAfter(r.to)) {
      continue;
    }
    final a = e.amount;
    if (a == null) return null;
    sum += a;
    any = true;
  }
  return any ? sum : Decimal.zero;
}
