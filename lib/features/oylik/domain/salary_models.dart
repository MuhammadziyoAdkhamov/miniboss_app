import 'package:decimal/decimal.dart';

class SalaryPeriod {
  const SalaryPeriod({
    required this.id,
    required this.start,
    required this.end,
    required this.closed,
  });
  final int id;
  final DateTime start;
  final DateTime end;
  final bool closed;

  SalaryPeriod copyWith({bool? closed}) => SalaryPeriod(
    id: id,
    start: start,
    end: end,
    closed: closed ?? this.closed,
  );
}

class SalaryRow {
  const SalaryRow({
    required this.id,
    required this.workerId,
    required this.fio,
    required this.fixed,
    required this.pieces,
    required this.earned,
    required this.bonus,
    required this.penalty,
    required this.paid,
  });
  final int id;
  final int workerId;
  final String fio;
  final bool fixed;
  final int pieces;
  final Decimal earned;
  final Decimal bonus;
  final Decimal penalty;
  final Decimal paid;

  Decimal get total => earned + bonus - penalty;
  Decimal get balance => total - paid;

  SalaryRow copyWith({
    int? pieces,
    Decimal? earned,
    Decimal? bonus,
    Decimal? penalty,
    Decimal? paid,
  }) => SalaryRow(
    id: id,
    workerId: workerId,
    fio: fio,
    fixed: fixed,
    pieces: pieces ?? this.pieces,
    earned: earned ?? this.earned,
    bonus: bonus ?? this.bonus,
    penalty: penalty ?? this.penalty,
    paid: paid ?? this.paid,
  );
}

class SalaryReport {
  const SalaryReport({
    required this.period,
    required this.rows,
    this.unpriced = 0,
  });
  final SalaryPeriod period;
  final List<SalaryRow> rows;
  final int unpriced;

  Decimal get totalPayable => rows.fold(Decimal.zero, (a, r) => a + r.total);
  Decimal get totalPaid => rows.fold(Decimal.zero, (a, r) => a + r.paid);
}
