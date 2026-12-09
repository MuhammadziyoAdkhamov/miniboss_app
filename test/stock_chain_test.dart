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
    expect(balanceOf(c, ChainStep.cleaning), 70);
    expect(balanceOf(c, ChainStep.ironing), 0);
    expect(c.steps.firstWhere((s) => s.step == ChainStep.sewing).today, 10);
    expect(c.packed, 120);
    expect(c.packedToday, 0);
    // Dazmol hech narsa yozmagan, upakovka 120 yozgan — qat'iy zanjirda
    // ortiqcha (xato) sanaladi.
    expect(c.packedOver, 120);

    // Bichuv shu modelni yozmagan: tikuvga 0 ta kelgan.
    expect(c.available(tikuv, 80), (from: bichuv, left: -360));
    expect(c.available(chistka, 80), (from: tikuv, left: 290));
    expect(c.available(dazmol, 80), (from: chistka, left: 70));
    expect(c.available(upakovka, 80), (from: dazmol, left: -120));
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
    // Ikkinchi filialda bichuv hali yozmagan: 0 ta kelgan.
    expect(c.available(tikuv2, 1), (from: bichuv2, left: -80));
  });

  test('komplekt: qismlar turli kunda — bir marta, eng kam qism', () {
    WorkEntry w(Department d, int qty, int type, DateTime day) => WorkEntry(
      id: ++_id,
      date: day,
      workerId: 1,
      departmentId: d.id,
      modelId: 1,
      typeId: type,
      quantity: qty,
    );
    final c = StockChain.from(servers, [
      w(bichuv, 70, 1, yesterday), // kofta kecha
      w(bichuv, 70, 2, today), // ishton bugun
    ], today);
    // 140 emas: 70 ta komplekt.
    expect(c.available(tikuv, 1)!.left, 70);
    final d = StockChain.from(servers, [
      w(bichuv, 70, 1, today),
      w(bichuv, 50, 2, today),
    ], today);
    // Kofta 70, Ishton 50 → to'liq komplekt 50.
    expect(d.available(tikuv, 1)!.left, 50);
  });

  test('qoldiq qism va rang boyicha hisoblanadi', () {
    WorkEntry w(Department d, int qty, int type, {int? color}) => WorkEntry(
      id: ++_id,
      date: yesterday,
      workerId: 1,
      departmentId: d.id,
      modelId: 1,
      typeId: type,
      colorId: color,
      quantity: qty,
    );
    final c = StockChain.from(servers, [
      w(bichuv, 100, 1, color: 7), // kofta, oq
      w(bichuv, 60, 1, color: 8), // kofta, pushti
      w(bichuv, 50, 2), // ishton, rangsiz
      w(tikuv, 40, 1, color: 7),
    ], today);

    var a = c.availableFor(tikuv, 1, typeId: 1, colorId: 7)!;
    expect(
      (a.came, a.done, a.left, a.byPart, a.byColor),
      (100, 40, 60, true, true),
    );

    a = c.availableFor(tikuv, 1, typeId: 1, colorId: 8)!;
    expect((a.left, a.byColor), (60, true));

    // Bichuv ishtonni rangsiz yozgan: rang tanlansa ham qism bo'yicha.
    a = c.availableFor(tikuv, 1, typeId: 2, colorId: 7)!;
    expect((a.left, a.byPart, a.byColor), (50, true, false));

    // Qism berilmasa — to'liq komplekt: Kofta 160, Ishton 50 → 50 ta;
    // Tikuv hali bitta ham to'liq komplekt (Ishtonsiz) tikmagan.
    a = c.availableFor(tikuv, 1)!;
    expect((a.left, a.byPart), (50, false));

    // Bichuv — birinchi bosqich, tekshirilmaydi.
    expect(c.availableFor(bichuv, 1, typeId: 1), isNull);
  });

  test(
    'oraliq bosqich yozmagan boʼlsa 0 ta keladi, kichik ombor ixtiyoriy',
    () {
      const kichik = Department(130, 'Кичик омбор', branchId: 1);
      // Kichik omborda yozuv yo'q: tikuvdan to'g'ri chistkaga o'tadi.
      var c = StockChain.from(
        [...servers, kichik],
        [e(tikuv, 1, 300, yesterday)],
        today,
      );
      expect(c.available(chistka, 1), (from: tikuv, left: 300));
      // Chistka yozmagan: dazmolga 0 ta kelgan (o'tkazish avtomatik).
      expect(c.available(dazmol, 1), (from: chistka, left: 0));
      // Kichik ombor zanjirdan tashqarida: yozuv bo'lsa ham chistka
      // tikuvdan oladi (qolib ketgani kichik omborda turadi).
      c = StockChain.from(
        [...servers, kichik],
        [e(tikuv, 1, 300, yesterday), e(kichik, 1, 120, today)],
        today,
      );
      expect(c.available(chistka, 1)?.from, tikuv);
    },
  );

  test('boʼlimi yoʼq bosqichlar missing roʼyxatida', () {
    final c = StockChain.from([bichuv, tikuv], [], today);
    // Kichik ombor ham ro'yxatda, lekin bosh sahifa uni "+" qilib ko'rsatmaydi.
    expect(c.missing, [
      ChainStep.smallStore,
      ChainStep.cleaning,
      ChainStep.ironing,
      ChainStep.packaging,
    ]);
    expect(StockChain.from(servers, [], today).missing, [ChainStep.smallStore]);
  });

  test('keyingi bosqich qabul qilgan qism eng eskidan boshlab otadi', () {
    final old = e(tikuv, 1, 100, yesterday);
    final fresh = e(tikuv, 1, 50, today);
    final c = StockChain.from(servers, [
      old,
      fresh,
      e(chistka, 1, 120, today),
    ], today);
    expect(c.passedOf(old.id), 100);
    expect(c.passedOf(fresh.id), 20);
    // Oxirgi bosqich yozuvlari hech qayerga otmaydi.
    final pack = e(upakovka, 1, 10, today);
    expect(StockChain.from(servers, [pack], today).passedOf(pack.id), 0);
  });
}
