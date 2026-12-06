import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/data/catalog_repository.dart';
import 'package:miniboss/core/network/api_exception.dart';
import 'package:miniboss/core/utils/format.dart';
import 'package:miniboss/data/demo/demo_store.dart';
import 'package:miniboss/features/auth/domain/user.dart';
import 'package:miniboss/features/ish_yozish/data/work_repository.dart';
import 'package:miniboss/features/ish_yozish/domain/work_models.dart';
import 'package:miniboss/features/oylik/data/salary_repository.dart';
import 'package:miniboss/features/sotuv/data/sale_repository.dart';
import 'package:miniboss/features/sotuv/domain/sale_models.dart';
import 'package:miniboss/features/xodimlar/data/staff_repository.dart';
import 'package:miniboss/features/xodimlar/domain/staff_models.dart';

final _bad = throwsA(isA<ApiException>().having((e) => e.status, 's', 400));

void main() {
  late DemoStore store;
  late DemoWorkRepository work;

  int stockOf(int colorId) => store.stock
      .where(
        (s) =>
            s.modelId == 2 &&
            s.typeId == 1 &&
            s.colorId == colorId &&
            s.sizeId == null,
      )
      .fold(0, (a, s) => a + s.quantity);

  Future<WorkEntry> pack(int quantity, {int colorId = 4}) async {
    await work.addEntry(
      WorkDraft(
        workerId: 61,
        departmentId: 6,
        modelId: 2,
        typeId: 1,
        colorId: colorId,
        quantity: quantity,
      ),
    );
    return store.entries.last;
  }

  setUp(() {
    store = DemoStore();
    work = DemoWorkRepository((store: store, notify: () {}), kDemoManager1);
  });

  test('upakovka yozuvi tayyor mahsulot qoldig‘iga qo‘shiladi', () async {
    final e = await pack(30);
    expect(stockOf(4), 30);
    await work.updateEntry(e.id, quantity: 50);
    expect(stockOf(4), 50);
    await work.updateEntry(e.id, colorId: 5);
    expect(stockOf(4), 0);
    expect(stockOf(5), 50);
    expect(store.entries.last.colorId, 5);
    await work.deleteEntry(e.id);
    expect(stockOf(5), 0);
  });

  test('tahrirda qism (tur) o‘zgarsa qoldiq ham ko‘chadi', () async {
    final e = await pack(30);
    await work.updateEntry(e.id, typeId: 2, note: '');
    expect(stockOf(4), 0);
    expect(store.entries.last.typeId, 2);
    expect(store.entries.last.note, '');
    expect(
      store.stock
          .where((s) => s.modelId == 2 && s.typeId == 2 && s.colorId == 4)
          .fold(0, (a, s) => a + s.quantity),
      30,
    );
  });

  test('bichuv qavat hisobi izohdan o‘qiladi', () {
    const calc = LayerCalc(20, 25);
    expect(calc.estimate, 500);
    expect(calc.note, '20×25=500');
    expect(LayerCalc.parse(calc.note)?.estimate, 500);
    expect(LayerCalc.parse('20 x 25')?.layers, 25);
    expect(LayerCalc.parse('12х3=36')?.perLayer, 12);
    expect(LayerCalc.parse('Кофта'), isNull);
    expect(LayerCalc.parse('0×5'), isNull);
    expect(LayerCalc.parse(null), isNull);
  });

  test('sotilgan mahsulotning upakovka yozuvi o‘chmaydi', () async {
    final e = await pack(30);
    await DemoSaleRepository(
      (store: store, notify: () {}),
    ).addSale(const SaleDraft(modelId: 2, typeId: 1, colorId: 4, quantity: 20));
    expect(stockOf(4), 10);
    await expectLater(work.deleteEntry(e.id), _bad);
    await expectLater(work.updateEntry(e.id, quantity: 15), _bad);
    expect(stockOf(4), 10);
    expect(store.entries.any((x) => x.id == e.id && x.quantity == 30), isTrue);
    await work.updateEntry(e.id, quantity: 40);
    expect(stockOf(4), 20);
  });

  test('tikuv yozuvi qoldiqqa ta’sir qilmaydi', () async {
    final before = store.stock.fold(0, (a, s) => a + s.quantity);
    await work.addEntry(
      const WorkDraft(
        workerId: 31,
        departmentId: 3,
        modelId: 2,
        typeId: 1,
        colorId: 4,
        quantity: 10,
      ),
    );
    expect(store.stock.fold(0, (a, s) => a + s.quantity), before);
  });

  test('joriy 15 kunlik davr ochiladi va hamma ishchi oylikda', () async {
    final salary = DemoSalaryRepository((store: store, notify: () {}));
    final today = tashkentToday();
    final current = (await salary.periods()).first;
    expect(!today.isBefore(current.start) && !today.isAfter(current.end), true);
    expect(current.closed, isFalse);

    final report = await salary.report(current.id);
    final cutter = report.rows.firstWhere((r) => r.workerId == 11);
    expect(cutter.pieces, 120);
    expect(report.rows.any((r) => r.fixed && r.paid == Decimal.zero), isTrue);

    final entry = store.entries.firstWhere(
      (e) => e.workerId == 11 && e.date == today,
    );
    await DemoWorkRepository((
      store: store,
      notify: () {},
    ), kDemoUsers[Role.admin]).deleteEntry(entry.id);
    final after = (await salary.report(current.id)).rows
        .firstWhere((r) => r.workerId == 11);
    expect(after.pieces, 120 - entry.quantity);
    expect(after.id, cutter.id);
  });

  test('ishlatilgan modelni o‘chirib bo‘lmaydi', () async {
    final catalog = DemoCatalogRepository((store: store, notify: () {}));
    final used = store.entries.first.modelId;
    await expectLater(catalog.deleteModel(used), _bad);
  });

  test('yangi ishchi ish yozishda chiqadi, bloklansa yashirinadi', () async {
    final staff = DemoStaffRepository((store: store, notify: () {}));
    await staff.save(
      const StaffMember(
        id: 0,
        fio: 'Янги Ишчи',
        phone: '+998901234567',
        role: Role.tikuvchi,
        departmentId: 3,
        branch: 2,
      ),
      password: '123456',
    );
    final m2 = DemoWorkRepository((store: store, notify: () {}), kDemoManager2);
    final fresh = (await m2.workers(3)).firstWhere((w) => w.fio == 'Янги Ишчи');
    expect(fresh.branch, 2);
    expect((await work.workers(3)).any((w) => w.id == fresh.id), isFalse);

    final member = store.staff.firstWhere((m) => m.id == fresh.id);
    await staff.save(member.copyWith(active: false));
    expect((await m2.workers(3)).any((w) => w.id == fresh.id), isFalse);
    await staff.delete(fresh.id);
    expect(store.staff.any((m) => m.id == fresh.id), isFalse);
  });

  test('ishi yozilgan xodimni o‘chirib bo‘lmaydi', () async {
    final staff = DemoStaffRepository((store: store, notify: () {}));
    await expectLater(staff.delete(31), _bad);
    expect(store.staff.any((m) => m.id == 31), isTrue);
  });

  test('har filial boshqaruvchisi faqat o‘z ishchilarini ko‘radi', () async {
    final m2 = DemoWorkRepository((store: store, notify: () {}), kDemoManager2);
    final mine1 = await work.allWorkers();
    final mine2 = await m2.allWorkers();
    expect(mine1, isNotEmpty);
    expect(mine2, isNotEmpty);
    expect(mine1.every((w) => w.branch == 1), isTrue);
    expect(mine2.every((w) => w.branch == 2), isTrue);
  });

  test('asosiy bosqichlar ID bo‘yicha emas, ma’nosi bo‘yicha topiladi', () {
    final demo = mainStages(store.departments);
    expect(demo[StageKind.cutting]?.id, 1);
    expect(demo[StageKind.sewing]?.id, 3);
    expect(demo[StageKind.packaging]?.id, 6);

    // 2-filial: ID'lar boshqa, nomlar lotincha, upakovka serverda yakuniy.
    final branch2 = mainStages(const [
      Department(7, 'Bichuv · Qo‘qon'),
      Department(8, 'Overlok'),
      Department(9, 'Tikuv · Qo‘qon'),
      Department(12, 'Qadoqlash', isFinal: true),
    ]);
    expect(branch2[StageKind.cutting]?.id, 7);
    expect(branch2[StageKind.sewing]?.id, 9);
    expect(branch2[StageKind.packaging]?.id, 12);

    // Nomi tanish bo'lmasa: birinchi bo'lim — bichuv, yakuniy — upakovka.
    final plain = mainStages(const [
      Department(20, 'A'),
      Department(21, 'B'),
      Department(22, 'C', isFinal: true),
    ]);
    expect(plain[StageKind.cutting]?.id, 20);
    expect(plain.containsKey(StageKind.sewing), isFalse);
    expect(plain[StageKind.packaging]?.id, 22);
  });
}
