import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/features/oylik/data/salary_repository.dart';
import 'package:miniboss/features/oylik/domain/salary_models.dart';

SalaryPeriod p(DateTime s, DateTime e) =>
    SalaryPeriod(id: 1, start: s, end: e, closed: false);

void main() {
  test('davr yoq bolsa bugungi yarim oy ochiladi', () {
    final r = missingPeriods([], DateTime(2026, 12, 20));
    expect(r.map((x) => (x.start, x.end)), [
      (DateTime(2026, 12, 16), DateTime(2026, 12, 31)),
    ]);
  });

  test('otkazib yuborilgan davrlar ham ochiladi', () {
    final r = missingPeriods([
      p(DateTime(2026, 11, 1), DateTime(2026, 11, 15)),
    ], DateTime(2026, 12, 7));
    expect(r.map((x) => (x.start, x.end)), [
      (DateTime(2026, 11, 16), DateTime(2026, 11, 30)),
      (DateTime(2026, 12, 1), DateTime(2026, 12, 15)),
    ]);
  });

  test('bugun davr ichida bolsa hech narsa kerak emas', () {
    expect(
      missingPeriods([
        p(DateTime(2026, 12, 1), DateTime(2026, 12, 15)),
      ], DateTime(2026, 12, 15)),
      isEmpty,
    );
  });
}
