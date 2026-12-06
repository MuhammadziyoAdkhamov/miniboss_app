import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:decimal/decimal.dart';
import 'package:miniboss/core/network/api_exception.dart';
import 'package:miniboss/core/models/catalog.dart';
import 'package:miniboss/core/storage/settings.dart';
import 'package:miniboss/core/sync/sync_controller.dart';
import 'package:miniboss/core/theme/app_colors.dart';
import 'package:miniboss/core/theme/app_theme.dart';
import 'package:miniboss/core/utils/format.dart';
import 'package:miniboss/core/utils/translit.dart';
import 'package:miniboss/data/demo/demo_store.dart';
import 'package:miniboss/features/auth/domain/user.dart';
import 'package:miniboss/features/auth/presentation/auth_controller.dart';
import 'package:miniboss/features/auth/presentation/login_screen.dart';
import 'package:miniboss/features/buyurtma/presentation/order_detail_screen.dart';
import 'package:miniboss/features/buyurtma/presentation/orders_screen.dart';
import 'package:miniboss/features/catalog/presentation/models_screen.dart';
import 'package:miniboss/features/hisobot/presentation/reports_screen.dart';
import 'package:miniboss/features/home/presentation/home_screen.dart';
import 'package:miniboss/features/ish_yozish/presentation/department_screen.dart';
import 'package:miniboss/features/ish_yozish/domain/work_models.dart';
import 'package:miniboss/features/ish_yozish/data/work_repository.dart';
import 'package:miniboss/features/ish_yozish/presentation/my_work_screen.dart';
import 'package:miniboss/features/ish_yozish/presentation/today_entries_screen.dart';
import 'package:miniboss/features/ish_yozish/presentation/work_screen.dart';
import 'package:miniboss/features/oylik/presentation/my_salary_screen.dart';
import 'package:miniboss/features/oylik/presentation/salary_screen.dart';
import 'package:miniboss/features/oylik/data/salary_repository.dart';
import 'package:miniboss/features/oylik/domain/salary_models.dart';
import 'package:miniboss/features/profil/presentation/profile_screen.dart';
import 'package:miniboss/features/sotuv/presentation/sale_screen.dart';
import 'package:miniboss/features/sotuv/presentation/sales_screen.dart';
import 'package:miniboss/features/xodimlar/presentation/passwords_screen.dart';
import 'package:miniboss/features/xodimlar/presentation/staff_screen.dart';
import 'package:miniboss/features/ombor/presentation/fabric_screen.dart';
import 'package:miniboss/features/sotuv/data/sale_repository.dart';
import 'package:miniboss/features/sotuv/domain/sale_models.dart';
import 'package:miniboss/l10n/app_localizations.dart';

void main() {
  test('theme palette and preference support all three choices', () async {
    final light = buildTheme(AppThemeMode.light).extension<AppPalette>()!;
    final dark = buildTheme(AppThemeMode.dark).extension<AppPalette>()!;
    final blackGold = buildTheme(AppThemeMode.blackGold)
        .extension<AppPalette>()!;
    expect(light.bg, isNot(dark.bg));
    expect(dark.bg, isNot(blackGold.bg));

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPrefsProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    await container
        .read(settingsProvider.notifier)
        .setTheme(AppThemeMode.blackGold);
    expect(prefs.getString('theme_mode'), AppThemeMode.blackGold.name);
    expect(container.read(settingsProvider).theme, AppThemeMode.blackGold);
  });

  test('department display name hides combined label', () {
    expect(Department(1, 'Тикув (бирлашган)').displayName, 'Тикув');
    expect(Department(2, 'Tikuv (Birlashgan)').displayName, 'Tikuv');
    expect(Department(3, 'Бичув').displayName, 'Бичув');
  });

  test('new work entries include a precise recorded time', () async {
    final store = DemoStore();
    final repo = DemoWorkRepository((
      store: store,
      notify: () {},
    ), kDemoManager1);
    await repo.addEntry(
      const WorkDraft(
        workerId: 31,
        departmentId: 3,
        modelId: 1,
        typeId: 1,
        quantity: 1,
        note: 'Манжет',
      ),
    );
    expect(store.entries.last.recordedAt, isNotNull);
    expect(store.entries.last.writerId, kDemoManager1.id);
    expect(store.entries.last.note, 'Манжет');
  });

  test('upakovka yozuvi tayyor mahsulot qoldig‘ini yangilaydi', () async {
    final store = DemoStore();
    final repo = DemoWorkRepository((
      store: store,
      notify: () {},
    ), kDemoManager1);
    int currentStock() => store.stock
        .firstWhere(
          (s) =>
              s.modelId == 1 &&
              s.typeId == 1 &&
              s.colorId == 1 &&
              s.sizeId == 2,
        )
        .quantity;
    final initial = currentStock();
    await repo.addEntry(
      const WorkDraft(
        workerId: 61,
        departmentId: 6,
        modelId: 1,
        typeId: 1,
        colorId: 1,
        sizeId: 2,
        quantity: 5,
      ),
    );
    final entry = store.entries.last;
    expect(currentStock(), initial + 5);
    await repo.updateEntry(entry.id, quantity: 8);
    expect(currentStock(), initial + 8);
    await repo.deleteEntry(entry.id);
    expect(currentStock(), initial);
  });

  test('boshqaruvchi faqat o‘z filialini va o‘z yozuvini ko‘radi', () async {
    final store = DemoStore();
    final m1 = DemoWorkRepository((store: store, notify: () {}), kDemoManager1);
    final admin = DemoWorkRepository((
      store: store,
      notify: () {},
    ), kDemoUsers[Role.admin]);
    expect((await m1.workers(3)).map((w) => w.branch).toSet(), {1});
    expect((await admin.workers(3)).length, 5);
    final mine = await m1.writtenToday();
    expect(mine.entries.every((e) => e.writerId == kDemoManager1.id), isTrue);
    final all = await admin.writtenToday();
    expect(all.count, greaterThan(mine.count));
    final other = all.entries.firstWhere((e) => e.writerId == kDemoManager2.id);
    await expectLater(
      m1.deleteEntry(other.id),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 403)),
    );
    await admin.deleteEntry(other.id);
    final otherWorker = store.workers.firstWhere(
      (w) => w.branch != kDemoManager1.branch,
    );
    await expectLater(
      m1.addEntry(
        WorkDraft(
          workerId: otherWorker.id,
          departmentId: otherWorker.departmentId,
          modelId: 1,
          typeId: 1,
          quantity: 1,
        ),
      ),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 403)),
    );
  });

  test('kirill → lotin', () {
    expect(Translit.toLatin('Ўзбекистон'), 'Oʻzbekiston');
    expect(Translit.toLatin('Қўшиш'), 'Qoʻshish');
    expect(Translit.toLatin('Ёқаси'), 'Yoqasi');
    expect(Translit.toLatin('ЧИҚИШ'), 'CHIQISH');
    expect(Translit.toLatin('Мато келди'), 'Mato keldi');
    expect(Translit.toLatinIcu('Салом, {name}!'), 'Salom, {name}!');
  });

  test('raqam formati', () {
    expect(fmtNum('1140000.00'), '1 140 000');
    expect(fmtNum('340.000'), '340');
    expect(fmtNum('12.5'), '12.5');
  });

  test('demo sotuv: omborda yetarli bo‘lmasa 400', () async {
    final repo = DemoSaleRepository((store: DemoStore(), notify: () {}));
    final row = (await repo.stock()).first;
    final draft = SaleDraft(
      modelId: row.modelId,
      typeId: row.typeId,
      colorId: row.colorId,
      sizeId: row.sizeId,
      quantity: row.quantity + 1,
    );
    await expectLater(
      repo.addSale(draft),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 400)),
    );
  });

  test(
    'demo sotuv tahriri va o‘chirilishi tayyor mahsulot qoldig‘ini tiklaydi',
    () async {
      final store = DemoStore();
      final repo = DemoSaleRepository((store: store, notify: () {}));
      final initial = store.stock.firstWhere(
        (s) =>
            s.modelId == 1 && s.typeId == 1 && s.colorId == 1 && s.sizeId == 2,
      );
      await repo.addSale(
        const SaleDraft(
          modelId: 1,
          typeId: 1,
          colorId: 1,
          sizeId: 2,
          quantity: 10,
        ),
      );
      final sale = store.sales.last;
      int currentStock() => store.stock
          .firstWhere(
            (s) =>
                s.modelId == 1 &&
                s.typeId == 1 &&
                s.colorId == 1 &&
                s.sizeId == 2,
          )
          .quantity;
      expect(currentStock(), initial.quantity - 10);

      await repo.updateSale(sale.id, quantity: 14);
      expect(currentStock(), initial.quantity - 14);
      await expectLater(
        repo.updateSale(sale.id, quantity: initial.quantity + 1),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 400)),
      );
      expect(currentStock(), initial.quantity - 14);

      await repo.deleteSale(sale.id);
      expect(currentStock(), initial.quantity);
    },
  );

  test(
    'yopiq davrda ish o‘zgarmaydi va oylikdan ortiq to‘lov berilmaydi',
    () async {
      final store = DemoStore();
      final deps = (store: store, notify: () {});
      final today = tashkentToday();
      store.periods.add(
        SalaryPeriod(id: 99, start: today, end: today, closed: true),
      );
      final entry = store.entries.firstWhere(
        (e) => e.workerId == 31 && e.date == today,
      );
      final bossWork = DemoWorkRepository(deps, kDemoUsers[Role.bos]);
      await expectLater(
        bossWork.updateEntry(entry.id, quantity: entry.quantity + 1),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 400)),
      );

      final salary = DemoSalaryRepository(deps);
      final row = (await salary.report(1)).rows.firstWhere((r) => r.id == 5);
      await expectLater(
        salary.pay(1, row.id, row.balance + Decimal.fromInt(1)),
        throwsA(isA<ApiException>().having((e) => e.status, 'status', 400)),
      );
      expect(
        (await salary.report(1)).rows.firstWhere((r) => r.id == row.id).paid,
        row.paid,
      );
    },
  );

  for (final role in Role.values) {
    testWidgets('bosh sahifa: ${role.name}', (tester) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(_app(const HomeScreen(), role));
      await tester.pumpAndSettle();
      final single = role == Role.bos || role == Role.admin;
      if (role == Role.boshqaruvchi) {
        final tabs = tester.widget<CupertinoTabBar>(
          find.byType(CupertinoTabBar),
        );
        final l = AppL10n.of(tester.element(find.byType(CupertinoTabBar)));
        expect(tabs.items.length, 3);
        expect(tabs.items[1].label, l.photos);
        expect(tabs.items[2].label, l.orders);
      } else if (single) {
        expect(find.byType(CupertinoTabBar), findsNothing);
      } else {
        final tabs = tester.widget<CupertinoTabBar>(
          find.byType(CupertinoTabBar),
        );
        final l = AppL10n.of(tester.element(find.byType(CupertinoTabBar)));
        expect(tabs.items.length, switch (role) {
          Role.sotuvchi => 4,
          Role.omborchi => 3,
          _ => 3,
        });
        expect(
          tabs.items.last.label,
          role == Role.omborchi ? l.purchases : l.mySalary,
        );
      }
      if (role == Role.boshqaruvchi) {
        expect(find.text('Бугун'), findsNothing);
        expect(find.text('Бичилган'), findsOneWidget);
        expect(find.text('Тикув'), findsOneWidget);
        expect(find.text('Асосий омбор'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);

      await _setSize(tester, const Size(1000, 800));
      await tester.pumpWidget(_app(const HomeScreen(), role));
      await tester.pumpAndSettle();
      expect(
        find.byType(NavigationRail),
        single ? findsNothing : findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  final screens = <String, (Role, Widget)>{
    'work': (Role.admin, const WorkScreen()),
    'todayEntries': (Role.admin, const TodayEntriesScreen()),
    'department': (Role.bos, const DepartmentScreen(id: 3)),
    'myWork': (Role.tikuvchi, const MyWorkScreen()),
    'sale': (Role.bos, const SaleScreen()),
    'saleSeller': (Role.sotuvchi, const SaleScreen()),
    'sales': (Role.bos, const SalesScreen()),
    'fabric': (Role.admin, const FabricScreen()),
    'salary': (Role.bos, const SalaryScreen()),
    'mySalary': (Role.tikuvchi, const MySalaryScreen()),
    'orders': (Role.bos, const OrdersScreen()),
    'orderDetail': (Role.bos, const OrderDetailScreen(id: 3)),
    'staff': (Role.bos, const StaffScreen()),
    'reports': (Role.bos, const ReportsScreen()),
    'profile': (Role.sotuvchi, const ProfileScreen()),
  };
  for (final e in screens.entries) {
    for (final size in const [Size(390, 844), Size(1000, 800)]) {
      for (final locale in const [kCyrl, kLatn]) {
        testWidgets(
          'ekran: ${e.key} ${size.width.toInt()} ${locale.scriptCode ?? 'latn'}',
          (tester) async {
            await _setSize(tester, size);
            await tester.pumpWidget(
              _app(e.value.$2, e.value.$1, locale: locale),
            );
            await tester.pumpAndSettle();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('lotin yozuvi', (tester) async {
    await _setSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      _app(const HomeScreen(), Role.sotuvchi, locale: kLatn),
    );
    await tester.pumpAndSettle();
    expect(find.text('Bosh sahifa'), findsOneWidget);
    expect(find.text('Бош саҳифа'), findsNothing);
  });

  testWidgets('login oynasida tema tanlash mumkin', (tester) async {
    await _setSize(tester, const Size(320, 844));
    await tester.pumpWidget(_app(const LoginScreen(), Role.bos));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.palette_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Қора ва тилларанг'), findsOneWidget);

    await tester.tap(find.text('Қора ва тилларанг'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.palette_outlined));
    await tester.pumpAndSettle();
    final themeItems = tester.widgetList<CheckedPopupMenuItem<AppThemeMode>>(
      find.byType(CheckedPopupMenuItem<AppThemeMode>),
    );
    expect(
      themeItems
          .singleWhere((item) => item.value == AppThemeMode.blackGold)
          .checked,
      isTrue,
    );
  });

  testWidgets('bugungi yozuvni bosib o‘chirish (tasdiq bilan)', (tester) async {
    await _setSize(tester, const Size(320, 2400));
    await tester.pumpWidget(
      _app(const TodayEntriesScreen(), Role.boshqaruvchi),
    );
    await tester.pumpAndSettle();
    (int, int) summary() {
      final s = tester.widget<Text>(find.textContaining(' ёзув · ')).data!;
      final n = RegExp(r'\d+').allMatches(s).map((m) => int.parse(m[0]!));
      return (n.first, n.last);
    }

    expect(find.byIcon(CupertinoIcons.delete), findsNothing);
    final (count, total) = summary();
    await tester.tap(find.text('30 та'));
    await tester.pumpAndSettle();
    expect(find.text('Сонини ўзгартириш'), findsOneWidget);
    await tester.tap(find.text('Ўчириш'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ўчириш').last);
    await tester.pumpAndSettle();
    expect(summary(), (count - 1, total - 30));
    expect(tester.takeException(), isNull);
  });

  testWidgets('mato narxi faqat boshliqqa ko‘rinadi', (tester) async {
    Future<bool> priceVisible(Role role) async {
      await tester.pumpWidget(_app(const FabricScreen(), role));
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('Футер').first);
      await tester.pumpAndSettle();
      return find.text('3. 1 кг нархи:').evaluate().isNotEmpty;
    }

    await _setSize(tester, const Size(1000, 800));
    expect(await priceVisible(Role.bos), isTrue);
    expect(await priceVisible(Role.admin), isFalse);
  });

  testWidgets('bichuvga: qoldiqdan ko‘p mato yuborib bo‘lmaydi', (
    tester,
  ) async {
    await _setSize(tester, const Size(1000, 800));
    await tester.pumpWidget(_app(const FabricScreen(), Role.admin));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Бичувга'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Футер').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '100000');
    await tester.pump();
    expect(find.text('Омборда етарли эмас'), findsOneWidget);
  });

  testWidgets('ish yozish: model kartasi va hisob (boshliq)', (tester) async {
    await _setSize(tester, const Size(390, 1600));
    final store = DemoStore();
    store.catalog.models.add(
      CatalogItem(1, '1101 — Туяқушча', rate: Decimal.fromInt(5000)),
    );
    final today = tashkentToday();
    store.entries.removeWhere((e) => e.workerId == 31 && e.date == today);
    for (final (id, colorId, quantity, componentName) in [
      (9001, 2, 50, 'Иштон'),
      (9002, 5, 14, 'Костюм'),
      (9003, 1, 15, 'Двойка'),
      (9004, 5, 14, 'Костюм'),
    ]) {
      store.entries.add(
        WorkEntry(
          id: id,
          date: today,
          workerId: 31,
          departmentId: 3,
          modelId: 1,
          typeId: 1,
          colorId: colorId,
          sizeId: 2,
          quantity: quantity,
          recordedAt: DateTime.now(),
          note: componentName,
          writerId: kDemoManager1.id,
        ),
      );
    }
    await tester.pumpWidget(
      _app(const WorkScreen(), Role.bos, demoStore: store),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Тикув').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Малика Каримова'));
    await tester.pumpAndSettle();
    expect(find.text('МОДЕЛЬ: 1101 — Туяқушча'), findsOneWidget);
    expect(find.text('28 та'), findsOneWidget);
    expect(find.text('93 та × 5 000 = 465 000 сўм'), findsOneWidget);
    expect(find.text('Иштон'), findsWidgets);
    expect(find.text('Костюм'), findsWidgets);
    expect(find.text('Двойка'), findsWidgets);
    await tester.tap(find.text('15 та').first);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Костюм'),
      ),
    );
    await tester.pump();
    await tester.tap(find.text('Сақлаш').last);
    await tester.pumpAndSettle();
    expect(find.text('Двойка'), findsNothing);
    final edited = store.entries.firstWhere((e) => e.id == 9003);
    expect((edited.typeId, edited.note), (3, ''));
    await tester.tap(find.byTooltip('Таҳрирлаш'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '1101 — Туяқушча Pro');
    await tester.tap(find.text('Сақлаш').last);
    await tester.pumpAndSettle();
    expect(find.text('МОДЕЛЬ: 1101 — Туяқушча Pro'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('manager profile update preserves branch access', (tester) async {
    await _setSize(tester, const Size(390, 844));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      _app(
        const ProfileScreen(),
        Role.boshqaruvchi,
        testUser: kDemoManager2,
        sharedPrefs: prefs,
      ),
    );
    await tester.pumpAndSettle();
    final l10n = AppL10n.of(tester.element(find.byType(ProfileScreen)));
    expect(find.text(l10n.unsent), findsNothing);
    await tester.tap(find.text(l10n.save));
    await tester.pumpAndSettle();
    final auth = ProviderScope.containerOf(
      tester.element(find.byType(ProfileScreen)),
    ).read(authProvider) as AuthLoggedIn;
    expect(auth.user.branch, 2);
  });

  testWidgets(
    'ish yozish: + bosib rang va son qo‘shiladi, narx ko‘rinmaydi (boshqaruvchi)',
    (tester) async {
      await _setSize(tester, const Size(390, 1600));
      await tester.pumpWidget(
        _app(const WorkScreen(departmentId: 3), Role.boshqaruvchi),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Малика Каримова'));
      await tester.pumpAndSettle();
      expect(find.textContaining('сўм'), findsNothing);
      await tester.tap(find.byIcon(CupertinoIcons.add).first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Қизил').last);
      await tester.pump();
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Кофта'),
        ),
      );
      await tester.pump();
      expect(find.text('+15'), findsNothing);
      await tester.enterText(find.byType(TextField).last, '30');
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField).last).controller!.text,
        '30',
      );
      await tester.tap(find.text('Сақлаш').last);
      await tester.pumpAndSettle();
      // Demo'da bu modeldan bichuvdan kelganidan ko'p yozilyapti — so'raydi.
      expect(find.textContaining('фақат'), findsOneWidget);
      await tester.tap(find.text('Барибир ёзиш'));
      await tester.pumpAndSettle();
      expect(find.text('30 та'), findsOneWidget);
      expect(find.text('ЖАМИ: 54 та'), findsOneWidget);
    },
  );

  testWidgets('bos: parollar — ilovaga kiradiganlar, kamida 8 belgi', (
    tester,
  ) async {
    await _setSize(tester, const Size(390, 1200));
    await tester.pumpWidget(_app(const PasswordsScreen(), Role.bos));
    await tester.pumpAndSettle();
    expect(find.text('Дилфуза Раҳмонова'), findsOneWidget);
    expect(find.text('Моҳира Султонова'), findsOneWidget);
    expect(find.text('Малика Каримова'), findsNothing);
    await tester.tap(find.text('Моҳира Султонова'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '123');
    await tester.tap(find.text('Сақлаш').last);
    await tester.pumpAndSettle();
    expect(find.text('Парол камида 8 белги бўлсин'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.tap(find.text('Моҳира Султонова'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'yangi1234');
    await tester.tap(find.text('Сақлаш').last);
    await tester.pumpAndSettle();
    expect(find.text('Сақланди'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('sotuv: mijozni bosib turib o‘zgartirish va o‘chirish', (
    tester,
  ) async {
    await _setSize(tester, const Size(390, 2000));
    await tester.pumpWidget(_app(const SaleScreen(), Role.admin));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('Чорсу дўкон'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Чорсу 2');
    await tester.pump();
    await tester.tap(find.text('Сақлаш').last);
    await tester.pumpAndSettle();
    expect(find.text('Чорсу 2'), findsOneWidget);
    await tester.longPress(find.text('Юнусобод бозор'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ўчириш'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ўчириш').last);
    await tester.pumpAndSettle();
    expect(find.text('Юнусобод бозор'), findsNothing);
  });

  testWidgets('boshqaruvchi model raqami va nomini o‘zi kiritib tahrirlaydi', (
    tester,
  ) async {
    await _setSize(tester, const Size(390, 844));
    await tester.pumpWidget(_app(const ModelsScreen(), Role.boshqaruvchi));
    await tester.pumpAndSettle();
    expect(find.text('Тедди'), findsNothing);
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(find.text('Модел рақами ёки номи'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '1101 — Туяқушча');
    await tester.tap(find.text('Сақлаш').last);
    await tester.pumpAndSettle();
    expect(find.text('1101 — Туяқушча'), findsOneWidget);
    await tester.longPress(find.text('1101 — Туяқушча'));
    await tester.pumpAndSettle();
    expect(find.text('Нархи (1 дона)'), findsNothing);
    await tester.enterText(find.byType(TextField).first, '1101 — Туяқушча Pro');
    await tester.tap(find.text('Сақлаш').last);
    await tester.pumpAndSettle();
    expect(find.text('1101 — Туяқушча Pro'), findsOneWidget);
  });
}

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(
  Widget child,
  Role role, {
  Locale locale = kCyrl,
  DemoStore? demoStore,
  AuthUser? testUser,
  SharedPreferences? sharedPrefs,
}) => ProviderScope(
  key: UniqueKey(),
  overrides: [
    authProvider.overrideWith(() => _TestAuth(testUser ?? kDemoUsers[role]!)),
    settingsProvider.overrideWith(() => _TestSettings(locale)),
    connectivityProvider.overrideWith((ref) => const Stream.empty()),
    if (sharedPrefs != null) sharedPrefsProvider.overrideWithValue(sharedPrefs),
    if (demoStore != null) demoStoreProvider.overrideWithValue(demoStore),
  ],
  child: MaterialApp(
    locale: locale,
    theme: buildTheme(),
    localizationsDelegates: const [
      AppL10n.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: AppL10n.supportedLocales,
    home: child,
  ),
);

class _TestAuth extends AuthController {
  _TestAuth(this.user);

  @override
  final AuthUser user;

  @override
  AuthState build() => AuthLoggedIn(user, demo: true);
}

class _TestSettings extends SettingsNotifier {
  _TestSettings(this.locale);
  final Locale locale;

  @override
  AppSettings build() =>
      AppSettings(locale: locale, baseUrl: 'http://localhost:8000');

  @override
  Future<void> setTheme(AppThemeMode theme) async {
    state = state.copyWith(theme: theme);
  }
}
