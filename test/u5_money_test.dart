import 'package:decimal/decimal.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/storage/settings.dart';
import 'package:miniboss/core/sync/sync_controller.dart';
import 'package:miniboss/core/theme/app_theme.dart';
import 'package:miniboss/core/utils/format.dart';
import 'package:miniboss/data/demo/demo_store.dart';
import 'package:miniboss/features/auth/domain/user.dart';
import 'package:miniboss/features/auth/presentation/auth_controller.dart';
import 'package:miniboss/features/moliya/data/finance_repository.dart';
import 'package:miniboss/features/ombor/presentation/fabric_screen.dart';
import 'package:miniboss/features/oylik/presentation/salary_screen.dart';
import 'package:miniboss/features/xarajat/domain/expense_models.dart';
import 'package:miniboss/features/xarajat/presentation/expenses_screen.dart';
import 'package:miniboss/l10n/app_localizations.dart';

void main() {
  group('parseMoney', () {
    Decimal d(String s) => Decimal.parse(s);
    final cases = <String, Decimal?>{
      '1 000,5': d('1000.5'),
      '1.000,5': d('1000.5'),
      '1,000.5': d('1000.5'),
      '50,000': d('50000'),
      '50 000': d('50000'),
      '1000.5': d('1000.5'),
      '1000,5': d('1000.5'),
      '12,5': d('12.5'),
      '0,500': d('0.5'),
      '1.000.000': d('1000000'),
      '1 500 000': d('1500000'),
      '1 500': d('1500'),
      '150000': d('150000'),
      ',5': d('0.5'),
      '5,': d('5'),
      '': null,
      '   ': null,
      'abc': null,
      '1,2,3': null,
      '1.000,5.5': null,
      '-5': null,
    };
    cases.forEach((input, want) {
      test('"$input" → $want', () => expect(parseMoney(input), want));
    });
  });

  test('moliya davri → /xarajatlar davr_turi va sana', () {
    final day = DateTime(2026, 12, 5);
    final r = (from: day, to: day);
    expect(expenseQuery(FinancePeriod.today, r).period, ExpensePeriod.day);
    expect(expenseQuery(FinancePeriod.yesterday, r).day, day);
    expect(expenseQuery(FinancePeriod.week, r).period, ExpensePeriod.week);
    expect(expenseQuery(FinancePeriod.month, r).period, ExpensePeriod.month);
    expect(expenseQuery(FinancePeriod.year, r).period, ExpensePeriod.year);
    final s = FinanceSummary(
      income: d100(),
      fabricCost: Decimal.fromInt(10),
      salaryPaid: Decimal.fromInt(20),
      purchases: Decimal.fromInt(30),
    );
    expect(s.expense, Decimal.fromInt(60));
    expect(s.profit, Decimal.fromInt(40));
  });

  test('moliya: kelmagan qism foydani "—" qiladi, qarz esa faqat o‘zini', () {
    // Faqat qarzlar kelmadi — foyda va chiqim baribir aniq.
    final debts = FinanceSummary(
      income: d100(),
      fabricCost: Decimal.fromInt(10),
      missing: const {FinancePart.debts},
    );
    expect(debts.profitOrNull, Decimal.fromInt(90));
    expect(debts.debtOrNull, isNull);
    expect(debts.profitMissing, isEmpty);
    // Mato hisoboti kelmadi — taxminiy foyda noto'g'ri bo'lardi: null.
    final fabric = FinanceSummary(
      income: d100(),
      missing: const {FinancePart.fabric},
    );
    expect(fabric.profitOrNull, isNull);
    expect(fabric.expenseOrNull, isNull);
    expect(fabric.profitMissing, {FinancePart.fabric});
    expect(fabric.incomeOrNull, d100());
    // Ish haqi yozuvlardan hisoblangan bo'lsa, oylik to'lovlari shart emas.
    final paid = FinanceSummary(
      income: d100(),
      missing: const {FinancePart.salaryPayments},
    ).withLabor(Decimal.fromInt(20));
    expect(paid.profitOrNull, Decimal.fromInt(80));
    expect(paid.cashNetOrNull, isNull);
  });

  testWidgets('oylik: davrni yopish tasdiq so‘raydi, bekor — ochiq qoladi', (
    tester,
  ) async {
    await _setSize(tester, const Size(600, 2400));
    await tester.pumpWidget(_app(const SalaryScreen(), Role.bos));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Давр ёпилсин'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Давр ёпилсинми?'), findsOneWidget);
    await tester.tap(find.text('Бекор қилиш'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Давр ёпилсинми?'), findsNothing);
    expect(find.widgetWithText(OutlinedButton, 'Давр ёпилсин'), findsOneWidget);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Давр ёпилсин'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(CupertinoAlertDialog),
        matching: find.text('Давр ёпилсин'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(OutlinedButton, 'Давр қайта очилсин'),
      findsOneWidget,
    );
  });

  testWidgets('ombor: omborchi qoldiqni tuzata olmaydi', (tester) async {
    await _setSize(tester, const Size(1000, 800));
    await tester.pumpWidget(_app(const FabricScreen(), Role.omborchi));
    await tester.pumpAndSettle();
    expect(find.text('Қолдиқни тузатиш учун матони босинг'), findsNothing);
    await tester.tap(find.text('Рибана'));
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoAlertDialog), findsNothing);
  });

  testWidgets('ombor: bos tuzatishida sabab kamida 3 harf', (tester) async {
    await _setSize(tester, const Size(1000, 800));
    final store = DemoStore();
    final before = store.fabrics.firstWhere((f) => f.name == 'Рибана').stock;
    await tester.pumpWidget(
      _app(const FabricScreen(), Role.bos, demoStore: store),
    );
    await tester.pumpAndSettle();
    expect(find.text('Қолдиқни тузатиш учун матони босинг'), findsOneWidget);
    await tester.tap(find.text('Рибана'));
    await tester.pumpAndSettle();
    // Bos avval filialni tanlaydi (mato filial bo'yicha).
    await tester.tap(
      find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(ListTile),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '55');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'ab');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Сабабни камида 3 ҳарф билан ёзинг'), findsOneWidget);
    expect(store.fabrics.firstWhere((f) => f.name == 'Рибана').stock, before);
  });

  testWidgets('bozorlik: "1.000,5" → 1000.5 so‘m yoziladi', (tester) async {
    await _setSize(tester, const Size(600, 1400));
    final store = DemoStore();
    final count = store.expenses.length;
    await tester.pumpWidget(
      _app(const ExpensesScreen(), Role.omborchi, demoStore: store),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Нима олинди'), 'Ип');
    await tester.enterText(
      find.widgetWithText(TextField, 'Тўланган пул'),
      '1.000,5',
    );
    await tester.pumpAndSettle();
    // Filialsiz omborchi filialni o'zi tanlaydi.
    await tester.tap(find.byType(ChoiceChip).first);
    await tester.pumpAndSettle();
    expect(find.textContaining('1 000.5'), findsWidgets);
    await tester.tap(find.text('Сақлаш'));
    await tester.pumpAndSettle();
    expect(store.expenses.length, count + 1);
    expect(store.expenses.last.amount, Decimal.parse('1000.5'));
  });
}

Decimal d100() => Decimal.fromInt(100);

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget child, Role role, {DemoStore? demoStore}) => ProviderScope(
  key: UniqueKey(),
  overrides: [
    authProvider.overrideWith(() => _TestAuth(kDemoUsers[role]!)),
    settingsProvider.overrideWith(_TestSettings.new),
    connectivityProvider.overrideWith((ref) => const Stream.empty()),
    if (demoStore != null) demoStoreProvider.overrideWithValue(demoStore),
  ],
  child: MaterialApp(
    locale: kCyrl,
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
  @override
  AppSettings build() =>
      const AppSettings(locale: kCyrl, baseUrl: 'http://localhost:8000');
}
