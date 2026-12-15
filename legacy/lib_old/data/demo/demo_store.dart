import 'dart:ui';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/catalog.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/format.dart';
import '../../features/auth/domain/user.dart';
import '../../features/buyurtma/domain/order_models.dart';
import '../../features/ish_yozish/domain/work_models.dart';
import '../../features/ombor/domain/fabric_models.dart';
import '../../features/oylik/domain/salary_models.dart';
import '../../features/sotuv/domain/sale_models.dart';
import '../../features/xarajat/domain/expense_models.dart';
import '../../features/xodimlar/domain/staff_models.dart';

class _Version extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

/// Demo ma'lumot o'zgarganda oshadi; demo repozitoriylar shuni kuzatadi.
final demoVersionProvider = NotifierProvider<_Version, int>(_Version.new);

final demoStoreProvider = Provider<DemoStore>((_) => DemoStore());

const kDemoUsers = {
  Role.bos: AuthUser(
    id: 1001,
    fio: 'Бошлиқ',
    role: Role.bos,
    phone: '+998900000001',
    firstName: 'Бошлиқ',
  ),
  Role.admin: AuthUser(
    id: 1002,
    fio: 'Дилфуза Раҳмонова',
    role: Role.admin,
    phone: '+998900000002',
    firstName: 'Дилфуза',
    departmentId: 3,
  ),
  Role.boshqaruvchi: kDemoManager1,
  Role.sotuvchi: AuthUser(
    id: 1003,
    fio: 'Нилуфар Алиева',
    role: Role.sotuvchi,
    phone: '+998900000003',
    firstName: 'Нилуфар',
  ),
  Role.omborchi: AuthUser(
    id: 1007,
    fio: 'Жасур Омонов',
    role: Role.omborchi,
    phone: '+998900000007',
    firstName: 'Жасур',
  ),
  Role.tikuvchi: AuthUser(
    id: 31,
    fio: 'Малика Каримова',
    role: Role.tikuvchi,
    phone: '+998900000004',
    firstName: 'Малика',
    departmentId: 3,
  ),
};

const kDemoManager1 = AuthUser(
  id: 1005,
  fio: 'Моҳира Султонова',
  role: Role.boshqaruvchi,
  phone: '+998900000005',
  firstName: 'Моҳира',
  branch: 1,
);

const kDemoManager2 = AuthUser(
  id: 1006,
  fio: 'Шаҳноза Каримова',
  role: Role.boshqaruvchi,
  phone: '+998900000006',
  firstName: 'Шаҳноза',
  branch: 2,
);

/// Kirish ekranidagi 5 ta tezkor kirish.
final kQuickLogins = <AuthUser>[
  kDemoUsers[Role.bos]!,
  kDemoUsers[Role.admin]!,
  kDemoManager1,
  kDemoManager2,
  kDemoUsers[Role.sotuvchi]!,
];

class DemoStore {
  DemoStore() {
    _seed();
  }

  int _id = 1000;
  int nextId() => ++_id;

  final catalog = Catalog(
    models: [],
    types: [
      const CatalogItem(1, 'Кофта'),
      const CatalogItem(2, 'Иштон'),
      const CatalogItem(3, 'Костюм'),
    ],
    colors: const [
      CatalogItem(4, 'Оқ', color: Color(0xFFF2F2F2)),
      CatalogItem(5, 'Пушти', color: Color(0xFFF28DB2)),
      CatalogItem(1, 'Кўк', color: Color(0xFF3B6FD1)),
      CatalogItem(2, 'Қора', color: Color(0xFF55555A)),
      CatalogItem(3, 'Қизил', color: Color(0xFFD64545)),
    ],
    sizes: const [
      CatalogItem(1, '14'),
      CatalogItem(2, '16'),
      CatalogItem(3, '18'),
      CatalogItem(4, '20'),
      CatalogItem(5, '22'),
    ],
  );

  /// Bos "Bo'limlar" sahifasida qo'shadi, nomini o'zgartiradi, o'chiradi.
  final departments = <Department>[
    const Department(1, 'Бичув'),
    const Department(2, 'Аверлок'),
    const Department(3, 'Тикув'),
    const Department(4, 'Чистка'),
    const Department(5, 'Дазмол'),
    const Department(6, 'Упаковка', isFinal: true),
  ];

  /// Ishchilar — xodimlar ro'yxatidan (ishchi roli va bo'limi borlar): bitta manba.
  List<Worker> get workers => [
    for (final s in staff)
      if (s.role == Role.tikuvchi && s.departmentId != null)
        Worker(
          id: s.id,
          fio: s.fio,
          departmentId: s.departmentId!,
          branch: s.branch ?? 1,
          active: s.active,
        ),
  ];

  static const _seedWorkers = [
    Worker(id: 11, fio: 'Жасур Тошматов', departmentId: 1),
    Worker(id: 12, fio: 'Ботир Нуриддинов', departmentId: 1, branch: 2),
    Worker(id: 21, fio: 'Ойбек Ҳамидов', departmentId: 2),
    Worker(id: 22, fio: 'Шаҳло Эргашева', departmentId: 2, branch: 2),
    Worker(id: 31, fio: 'Малика Каримова', departmentId: 3),
    Worker(id: 32, fio: 'Дилноза Юсупова', departmentId: 3),
    Worker(id: 33, fio: 'Севара Раҳимова', departmentId: 3),
    Worker(id: 34, fio: 'Нодира Алиева', departmentId: 3, branch: 2),
    Worker(id: 35, fio: 'Зилола Қосимова', departmentId: 3, branch: 2),
    Worker(id: 41, fio: 'Гулнора Саидова', departmentId: 4),
    Worker(id: 42, fio: 'Дилдора Мирзаева', departmentId: 4, branch: 2),
    Worker(id: 51, fio: 'Мафтуна Абдуллаева', departmentId: 5),
    Worker(id: 52, fio: 'Хурматой Ҳасанова', departmentId: 5, branch: 2),
    Worker(id: 61, fio: 'Рустам Исмоилов', departmentId: 6),
    Worker(id: 62, fio: 'Азиза Турсунова', departmentId: 6, branch: 2),
  ];

  /// Har filialning boshqaruvchisi (yozuvni kim yozgani).
  static const branchWriters = {1: 1005, 2: 1006};

  int branchOf(int workerId) =>
      staff.where((s) => s.id == workerId).firstOrNull?.branch ?? 1;

  final entries = <WorkEntry>[];

  /// Tayyor mahsulot qoldig'ini o'zgartiradi; manfiy bo'lib qolsa — 400, hech narsa o'zgarmaydi.
  void adjustStock({
    required int modelId,
    required int typeId,
    required int? colorId,
    required int? sizeId,
    required int delta,
  }) {
    final i = stock.indexWhere(
      (s) =>
          s.modelId == modelId &&
          s.typeId == typeId &&
          s.colorId == colorId &&
          s.sizeId == sizeId,
    );
    final current = i < 0 ? 0 : stock[i].quantity;
    final updated = current + delta;
    if (updated < 0) {
      throw ApiException(
        status: 400,
        detail: 'Омборда етарли эмас: бор $current та, сўралди ${-delta} та',
      );
    }
    final row = StockRow(
      modelId: modelId,
      typeId: typeId,
      colorId: colorId,
      sizeId: sizeId,
      quantity: updated,
    );
    if (i < 0) {
      stock.add(row);
    } else {
      stock[i] = row;
    }
  }

  /// Model biror yozuv, qoldiq, sotuv yoki zakazda ishlatilganmi.
  bool modelInUse(int modelId) =>
      entries.any((e) => e.modelId == modelId) ||
      stock.any((s) => s.modelId == modelId && s.quantity > 0) ||
      sales.any((s) => s.modelId == modelId) ||
      orders.any((o) => o.modelId == modelId);

  final stock = <StockRow>[];
  final customers = <Customer>[];
  final sales = <SaleRecord>[];
  var fabrics = <Fabric>[];
  final expenses = <Expense>[];
  final periods = <SalaryPeriod>[];
  final salaryRows = <int, List<SalaryRow>>{};
  final orders = <Order>[];
  final staff = <StaffMember>[];

  void _seed() {
    _seedStaff();
    final today = tashkentToday();
    void add(int w, int d, int m, int t, int c, int s, int q, {int ago = 0}) =>
        entries.add(
          WorkEntry(
            id: nextId(),
            date: today.subtract(Duration(days: ago)),
            workerId: w,
            departmentId: d,
            modelId: m,
            typeId: t,
            colorId: c,
            sizeId: s,
            quantity: q,
            writerId: branchWriters[branchOf(w)],
          ),
        );

    final p1 = DateTime(today.year, today.month - 1, 16);
    final p2 = DateTime(today.year, today.month - 1, 1);
    void past(DateTime start, int day, int w, int m, int c, int q) =>
        entries.add(
          WorkEntry(
            id: nextId(),
            date: start.add(Duration(days: day)),
            workerId: w,
            departmentId: 3,
            modelId: m,
            typeId: 1,
            colorId: c,
            quantity: q,
          ),
        );
    past(p1, 1, 31, 1, 4, 10);
    past(p1, 2, 31, 1, 5, 14);
    past(p1, 4, 31, 2, 3, 20);
    past(p1, 5, 31, 2, 1, 5);
    past(p1, 1, 32, 1, 2, 40);
    past(p1, 3, 32, 1, 1, 36);
    past(p1, 2, 34, 4, 4, 22);
    past(p1, 6, 34, 2, 3, 26);
    past(p1, 3, 35, 3, 1, 20);
    past(p1, 7, 35, 3, 2, 15);
    past(p2, 2, 31, 1, 4, 18);
    past(p2, 5, 31, 1, 5, 16);
    past(p2, 3, 32, 2, 1, 60);
    past(p2, 8, 32, 2, 2, 40);

    add(31, 3, 1, 1, 4, 2, 10);
    add(31, 3, 1, 1, 5, 2, 14);
    add(31, 3, 2, 1, 3, 2, 20);
    add(32, 3, 1, 2, 2, 1, 40);
    add(33, 3, 4, 3, 4, 3, 36);
    add(34, 3, 1, 1, 2, 2, 18);
    add(35, 3, 1, 2, 2, 1, 12);
    add(11, 1, 1, 1, 1, 2, 30);
    add(11, 1, 1, 1, 1, 2, 90);
    add(12, 1, 1, 1, 2, 2, 100);
    add(21, 2, 1, 1, 1, 2, 100);
    add(22, 2, 1, 2, 2, 1, 90);
    add(41, 4, 1, 1, 1, 2, 80);
    add(42, 4, 1, 2, 2, 1, 60);
    add(51, 5, 1, 1, 1, 2, 70);
    add(52, 5, 1, 2, 2, 1, 50);
    add(61, 6, 1, 1, 1, 2, 60);
    add(62, 6, 1, 1, 2, 2, 50);
    for (var i = 1; i <= 6; i++) {
      add(31, 3, 1, i.isEven ? 2 : 1, i.isEven ? 2 : 1, 2, 30 + i * 3, ago: i);
    }

    stock.addAll(const [
      StockRow(modelId: 1, typeId: 1, colorId: 1, sizeId: 2, quantity: 60),
      StockRow(modelId: 1, typeId: 1, colorId: 2, sizeId: 2, quantity: 30),
      StockRow(modelId: 1, typeId: 2, colorId: 2, sizeId: 1, quantity: 45),
      StockRow(modelId: 2, typeId: 1, colorId: 4, sizeId: 3, quantity: 80),
      StockRow(modelId: 3, typeId: 3, colorId: 4, sizeId: 3, quantity: 25),
    ]);
    for (final e in entries.where((e) => e.departmentId == 6)) {
      adjustStock(
        modelId: e.modelId,
        typeId: e.typeId,
        colorId: e.colorId,
        sizeId: e.sizeId,
        delta: e.quantity,
      );
    }

    customers.addAll(const [
      Customer(id: 1, name: 'Чорсу дўкон', phone: '+998901112233'),
      Customer(id: 2, name: 'Чилонзор дўкони'),
      Customer(id: 3, name: 'Юнусобод бозор'),
    ]);
    sales.addAll([
      SaleRecord(
        id: nextId(),
        date: today,
        modelId: 1,
        typeId: 1,
        colorId: 1,
        sizeId: 2,
        quantity: 50,
        customerId: 1,
        price: Decimal.fromInt(95000),
      ),
      SaleRecord(
        id: nextId(),
        date: today,
        modelId: 2,
        typeId: 1,
        colorId: 4,
        sizeId: 3,
        quantity: 40,
        customerId: 2,
        note: 'Нақд',
        price: Decimal.fromInt(60000),
      ),
    ]);
    for (final sale in sales) {
      adjustStock(
        modelId: sale.modelId,
        typeId: sale.typeId,
        colorId: sale.colorId,
        sizeId: sale.sizeId,
        delta: -sale.quantity,
      );
    }

    fabrics = [
      Fabric(
        id: 1,
        name: 'Футер 3-ип',
        unit: 'kg',
        stock: Decimal.fromInt(340),
      ),
      Fabric(id: 2, name: 'Кулирка', unit: 'kg', stock: Decimal.fromInt(95)),
      Fabric(id: 3, name: 'Рибана', unit: 'kg', stock: Decimal.fromInt(60)),
      Fabric(id: 4, name: 'Астар', unit: 'metr', stock: Decimal.fromInt(220)),
    ];

    final y = today.year;
    periods.addAll([
      SalaryPeriod(
        id: 2,
        start: DateTime(y, today.month - 1, 1),
        end: DateTime(y, today.month - 1, 15),
        closed: true,
      ),
      SalaryPeriod(
        id: 1,
        start: DateTime(y, today.month - 1, 16),
        end: DateTime(y, today.month, 0),
        closed: false,
      ),
    ]);
    SalaryRow row(
      int id,
      int w,
      String fio,
      int pieces,
      int earned,
      int paid, {
      bool fixed = false,
    }) => SalaryRow(
      id: id,
      workerId: w,
      fio: fio,
      fixed: fixed,
      pieces: pieces,
      earned: Decimal.fromInt(earned),
      bonus: Decimal.zero,
      penalty: Decimal.zero,
      paid: Decimal.fromInt(paid),
    );
    salaryRows[1] = [
      row(1, 31, 'Малика Каримова', 240, 150000, 150000),
      row(2, 32, 'Дилноза Юсупова', 320, 380000, 0),
      row(3, 34, 'Нодира Алиева', 900, 180000, 90000),
      row(4, 35, 'Зилола Қосимова', 1100, 430000, 200000),
      row(5, 1003, 'Нилуфар Алиева', 0, 1200000, 600000, fixed: true),
    ];
    salaryRows[2] = [
      row(11, 31, 'Малика Каримова', 280, 170000, 170000),
      row(12, 32, 'Дилноза Юсупова', 300, 350000, 350000),
      row(13, 1003, 'Нилуфар Алиева', 0, 1200000, 1200000, fixed: true),
    ];

    orders.addAll([
      Order(
        id: 1,
        modelId: 1,
        customerName: 'Чорсу дўкон',
        plan: 1000,
        ready: 340,
        sold: 90,
        deadline: today.add(const Duration(days: 12)),
        status: OrderStatus.jarayonda,
        lines: const [
          OrderLine(typeId: 1, colorId: 1, sizeId: 2, plan: 400, ready: 140),
          OrderLine(typeId: 2, colorId: 2, sizeId: 1, plan: 300, ready: 120),
          OrderLine(typeId: 3, colorId: 4, sizeId: 3, plan: 300, ready: 80),
        ],
      ),
      Order(
        id: 2,
        modelId: 3,
        customerName: 'Юнусобод бозор',
        plan: 200,
        ready: 120,
        sold: 40,
        deadline: today.subtract(const Duration(days: 3)),
        status: OrderStatus.jarayonda,
        lines: const [
          OrderLine(typeId: 3, colorId: 4, sizeId: 3, plan: 200, ready: 120),
        ],
      ),
      Order(
        id: 3,
        modelId: 2,
        plan: 500,
        ready: 500,
        sold: 500,
        status: OrderStatus.tugadi,
        deadline: today.subtract(const Duration(days: 20)),
      ),
    ]);
  }

  void _seedStaff() {
    staff.addAll([
      const StaffMember(
        id: 1001,
        fio: 'Бошлиқ',
        phone: '+998900000001',
        role: Role.bos,
      ),
      const StaffMember(
        id: 1002,
        fio: 'Дилфуза Раҳмонова',
        phone: '+998900000002',
        role: Role.admin,
        departmentId: 3,
      ),
      const StaffMember(
        id: 1005,
        fio: 'Моҳира Султонова',
        phone: '+998900000005',
        role: Role.boshqaruvchi,
        branch: 1,
      ),
      const StaffMember(
        id: 1006,
        fio: 'Шаҳноза Каримова',
        phone: '+998900000006',
        role: Role.boshqaruvchi,
        branch: 2,
      ),
      const StaffMember(
        id: 1003,
        fio: 'Нилуфар Алиева',
        phone: '+998900000003',
        role: Role.sotuvchi,
        monthlySalary: '1200000.00',
      ),
      for (final w in _seedWorkers)
        StaffMember(
          id: w.id,
          fio: w.fio,
          phone: '+99890${w.id.toString().padLeft(7, '1')}',
          role: Role.tikuvchi,
          departmentId: w.departmentId,
          branch: w.branch,
        ),
    ]);
  }
}
