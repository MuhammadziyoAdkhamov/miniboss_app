import 'package:decimal/decimal.dart';

/// Bozorlik / xarajat: omborchi bozordan olib kelgan narsa va uning puli.
class Expense {
  const Expense({
    required this.id,
    required this.name,
    required this.amount,
    required this.date,
    this.note,
    this.branchId,
    this.cancelled = false,
    this.createdAt,
    this.qty,
    this.kind = ExpenseKind.other,
    this.currency = 'UZS',
    this.originalAmount,
    this.rate,
  });
  final int id;

  /// Xarajat turi (ijara, kommunal, bozorlik, boshqa).
  final ExpenseKind kind;

  /// Kiritilgan valyuta; USD bo'lsa [originalAmount] dollarda, [amount] so'mda.
  final String currency;
  final Decimal? originalAmount;
  final Decimal? rate;
  final String name;
  final Decimal amount;
  final DateTime date;
  final String? note;
  final int? branchId;
  final bool cancelled;

  /// Yozilgan vaqt (Toshkent devor soati), server bersa.
  final DateTime? createdAt;

  /// Miqdor matni ("1 karobka", "5 kg") — server `miqdor`/`olchov` bersa.
  final String? qty;

  /// Saralash/ko'rsatish uchun vaqt: yozilgan vaqt, bo'lmasa sana.
  DateTime get stamp => createdAt ?? date;
}

/// Xarajat turi (server `tur`).
enum ExpenseKind {
  rent('ijara'),
  utilities('kommunal'),
  market('bozorlik'),
  other('boshqa');

  const ExpenseKind(this.api);
  final String api;

  static ExpenseKind parse(Object? v) => values.firstWhere(
    (k) => k.api == v?.toString(),
    orElse: () => ExpenseKind.other,
  );
}

/// Server `davr_turi`: kunlik / haftalik / oylik / yillik.
enum ExpensePeriod {
  day('kunlik'),
  week('haftalik'),
  month('oylik'),
  year('yillik');

  const ExpensePeriod(this.api);
  final String api;
}

/// Davrdagi faol (bekor qilinmagan) xarajatlar yig'indisi.
Decimal expenseTotal(Iterable<Expense> list) =>
    list.where((e) => !e.cancelled).fold(Decimal.zero, (a, e) => a + e.amount);
