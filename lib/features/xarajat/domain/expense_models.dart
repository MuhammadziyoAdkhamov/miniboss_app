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
  });
  final int id;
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
