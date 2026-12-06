import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/features/ish_yozish/domain/stock_chain.dart';
import 'package:miniboss/features/ish_yozish/domain/work_models.dart';

const tikuv = Department(9, 'Тикув', branchId: 1);
const bichuv = Department(125, 'Бичув', branchId: 1);
const averlok = Department(126, 'Аверлок', branchId: 1);
const chistka = Department(127, 'Чистка', branchId: 1);
const dazmol = Department(128, 'Дазмол', branchId: 1);
const upakovka = Department(129, 'Упаковка', isFinal: true, branchId: 1);
const servers = [tikuv, bichuv, averlok, chistka, dazmol, upakovka];

var _id = 0;
WorkEntry e(Department d, int model, int qty, DateTime date) => WorkEntry(
  id: ++_id,
  date: date,
  workerId: 1,
  departmentId: d.id,
  modelId: model,
  typeId: 1,
  quantity: qty,
);

int balanceOf(StockChain c, ChainStep s) =>
    c.steps.firstWhere((b) => b.step == s).balance;

void main() {
  final today = DateTime(2026, 12, 6);
  final yesterday = DateTime(2026, 12, 5);

  test('bo\'limlar nomidan taniladi, averlok zanjirga kirmaydi', () {
    expect(chainStepOf(bichuv), ChainStep.cutting);
    expect(chainStepOf(tikuv), ChainStep.sewing);
    expect(chainStepOf(averlok), isNull);
    expect(chainStepOf(chistka), ChainStep.cleaning);
    expect(chainStepOf(dazmol), ChainStep.ironing);
    expect(chainStepOf(upakovka), ChainStep.packaging);
    expect(
      chainStepOf(const Department(1, 'Кичик омбор')),
      ChainStep.smallStore,
    );
    expect(
      chainStepOf(const Department(1, 'Тикув · Чилонзор')),
      ChainStep.sewing,
    );
  });

  test('serverdagi haqiqiy yozuvlar (2026-12-06)', () {
    final c = StockChain.from(servers, [
      e(tikuv, 63, 21, DateTime(2026, 12, 2)),
      e(tikuv, 63, 1, DateTime(2026, 12, 3)),
      e(tikuv, 80, 350, yesterday),
      e(tikuv, 80, 10, today),
      e(bichuv, 77, 2400, yesterday),
      e(chistka, 80, 70, yesterday),
      e(upakovka, 80, 120, yesterday),
      e(averlok, 80, 500, yesterday),
    ], today);
    expect(
      [for (final s in c.steps) s.step],
      [
        ChainStep.cutting,
        ChainStep.sewing,
        ChainStep.cleaning,
        ChainStep.ironing,
      ],
    );
    expect(balanceOf(c, ChainStep.cutting), 2400);
    expect(balanceOf(c, ChainStep.sewing), 22 + 290);
    expect(balanceOf(c, ChainStep.cleaning), 0);
    expect(balanceOf(c, ChainStep.ironing), 0);
    expect(c.steps.firstWhere((s) => s.step == ChainStep.sewing).today, 10);
    expect(c.packed, 120);
    expect(c.packedToday, 0);
    // Chistka 70 berdi, upakovka 120 yozdi — 50 ta ortiqcha.
    expect(c.packedOver, 50);
    expect([for (final s in c.steps) s.over], [0, 0, 0, 0]);

    expect(c.available(tikuv, 80), isNull);
    expect(c.available(chistka, 80), (from: tikuv, left: 290));
    expect(c.available(dazmol, 80), (from: chistka, left: 70));
    expect(c.available(upakovka, 80), (from: chistka, left: -50));
    expect(c.available(averlok, 80), isNull);
    expect(c.available(bichuv, 77), isNull);
  });

  test('100 ta kelgan bo\'lsa, 120 yozish ortiqcha', () {
    final c = StockChain.from(servers, [
      e(bichuv, 1, 100, yesterday),
      e(tikuv, 1, 30, today),
    ], today);
    expect(balanceOf(c, ChainStep.cutting), 70);
    expect(balanceOf(c, ChainStep.sewing), 30);
    final a = c.available(tikuv, 1)!;
    expect(a.from, bichuv);
    expect(a.left, 70);
    expect(120 > a.left, isTrue);
    expect(70 > a.left, isFalse);
  });

  test('kelganidan ko\'p yozilsa — o\'sha bosqichda ortiqcha', () {
    final c = StockChain.from(servers, [
      e(bichuv, 1, 100, yesterday),
      e(tikuv, 1, 130, today),
      e(chistka, 1, 130, today),
      e(dazmol, 1, 150, today),
      e(bichuv, 2, 40, today),
      e(tikuv, 2, 50, today),
    ], today);
    StepBalance of(ChainStep s) => c.steps.firstWhere((b) => b.step == s);
    expect(of(ChainStep.cutting).balance, 0);
    expect(of(ChainStep.sewing).over, 30 + 10);
    expect(of(ChainStep.cleaning).over, 0);
    expect(of(ChainStep.ironing).over, 20);
    expect(of(ChainStep.cutting).over, 0);
    expect(c.packedOver, 0);
  });

  test('to\'liq oqim: har bosqichda turgani va ombor', () {
    final c = StockChain.from(servers, [
      e(bichuv, 1, 500, yesterday),
      e(tikuv, 1, 400, yesterday),
      e(chistka, 1, 300, yesterday),
      e(dazmol, 1, 250, today),
      e(upakovka, 1, 200, today),
    ], today);
    expect(balanceOf(c, ChainStep.cutting), 100);
    expect(balanceOf(c, ChainStep.sewing), 100);
    expect(balanceOf(c, ChainStep.cleaning), 50);
    expect(balanceOf(c, ChainStep.ironing), 50);
    expect(c.packed, 200);
    expect(c.packedToday, 200);
    expect(c.packedOver, 0);
    expect([for (final s in c.steps) s.over], [0, 0, 0, 0]);
    expect(c.available(upakovka, 1), (from: dazmol, left: 50));
  });

  test('filiallar alohida hisoblanadi', () {
    const bichuv2 = Department(201, 'Бичув', branchId: 2);
    const tikuv2 = Department(202, 'Тикув', branchId: 2);
    final c = StockChain.from(
      [...servers, bichuv2, tikuv2],
      [e(bichuv, 1, 100, today), e(tikuv2, 1, 80, today)],
      today,
    );
    expect(balanceOf(c, ChainStep.cutting), 100);
    expect(balanceOf(c, ChainStep.sewing), 80);
    expect(c.available(tikuv, 1), (from: bichuv, left: 100));
    expect(c.available(tikuv2, 1), isNull);
  });
}
