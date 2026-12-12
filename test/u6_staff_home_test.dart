import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/storage/settings.dart';
import 'package:miniboss/core/sync/sync_controller.dart';
import 'package:miniboss/core/theme/app_theme.dart';
import 'package:miniboss/core/widgets/kit.dart';
import 'package:miniboss/core/widgets/ui.dart';
import 'package:miniboss/data/demo/demo_store.dart';
import 'package:miniboss/features/auth/domain/user.dart';
import 'package:miniboss/features/auth/presentation/auth_controller.dart';
import 'package:miniboss/features/home/presentation/boss_overview.dart';
import 'package:miniboss/features/home/presentation/home_screen.dart';
import 'package:miniboss/features/xodimlar/presentation/staff_screen.dart';
import 'package:miniboss/l10n/app_localizations.dart';

void main() {
  Finder roleChoices() => find.byType(ChoiceGroup<Role>);
  Finder inRoles(String text) =>
      find.descendant(of: roleChoices(), matching: find.text(text));

  testWidgets('admin: faqat tikuvchi qo\'shadi, parol/chiqarish yo\'q', (
    tester,
  ) async {
    await _setSize(tester, const Size(390, 844));
    await tester.pumpWidget(_app(const StaffScreen(), Role.admin));
    await tester.pumpAndSettle();
    final l = AppL10n.of(tester.element(find.byType(StaffScreen)));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    expect(inRoles(roleLabel(l, Role.tikuvchi)), findsOneWidget);
    for (final r in Role.values.where((r) => r != Role.tikuvchi)) {
      expect(inRoles(roleLabel(l, r)), findsNothing, reason: r.name);
    }
    Navigator.of(tester.element(roleChoices())).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Нилуфар Алиева'));
    await tester.pumpAndSettle();
    expect(find.text(l.resetPassword), findsNothing);
    expect(find.text(l.forceLogout), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bos: hamma rol, parol/chiqarish; oylik vergul bilan', (
    tester,
  ) async {
    await _setSize(tester, const Size(390, 844));
    final store = DemoStore();
    await tester.pumpWidget(
      _app(const StaffScreen(), Role.bos, demoStore: store),
    );
    await tester.pumpAndSettle();
    final l = AppL10n.of(tester.element(find.byType(StaffScreen)));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    for (final r in Role.values) {
      expect(inRoles(roleLabel(l, r)), findsOneWidget, reason: r.name);
    }
    Navigator.of(tester.element(roleChoices())).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Нилуфар Алиева'));
    await tester.pumpAndSettle();
    expect(find.text(l.resetPassword), findsOneWidget);
    expect(find.text(l.forceLogout), findsOneWidget);

    final salary = find.widgetWithText(TextField, l.monthlySalary);
    // Noto'g'ri: xato ko'rinadi, saqlash tugmasi o'chadi.
    await tester.enterText(salary, '1,2,3');
    await tester.pump();
    expect(find.text(l.invalidAmount), findsOneWidget);
    expect(
      tester.widget<AppButton>(find.byType(AppButton)).onPressed,
      isNull,
    );

    await tester.enterText(salary, '1 500 000,5');
    await tester.pump();
    expect(find.text(l.invalidAmount), findsNothing);
    await tester.ensureVisible(find.byType(AppButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(AppButton));
    await tester.pumpAndSettle();
    expect(
      store.staff.firstWhere((m) => m.id == 1003).monthlySalary,
      '1500000.5',
    );
    expect(tester.takeException(), isNull);
  });

  for (final role in [Role.sotuvchi, Role.bos]) {
    testWidgets('bosh sahifa ${role.name}: 360dp, shrift 1.6 — toshmaydi', (
      tester,
    ) async {
      await _setSize(tester, const Size(360, 780));
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      // Pastki CupertinoTabBar (adaptive_scaffold.dart) 1.6 shriftda 1px
      // toshadi — bu boshqa birlik fayli; bu yerda faqat sahifa mazmuni.
      final errors = <FlutterErrorDetails>[];
      final old = FlutterError.onError;
      FlutterError.onError = errors.add;
      await tester.pumpWidget(_app(const HomeScreen(), role));
      await tester.pumpAndSettle();
      FlutterError.onError = old;
      expect(
        errors
            .where((e) => !e.toString().contains('CupertinoTabBar'))
            .map((e) => e.toString()),
        isEmpty,
      );
      if (role == Role.sotuvchi) {
        final l = AppL10n.of(tester.element(find.byType(HomeScreen)));
        // Demo omborida mol bor: "Omborda yo'q" ham, "Yuklanmoqda" ham yo'q.
        expect(find.text(l.stockEmpty), findsNothing);
        expect(find.text(l.loading), findsNothing);
      }
    });
  }

  testWidgets(
    'bos bosh sahifasi filial dashboardi va guruhlangan amallarni ko‘rsatadi',
    (tester) async {
      await _setSize(tester, const Size(390, 844));
      await tester.pumpWidget(
        _app(const HomeScreen(), Role.bos, demoStore: DemoStore()),
      );
      await tester.pumpAndSettle();
      final l = AppL10n.of(tester.element(find.byType(HomeScreen)));

      // Bos sahifasi (BossOverview): bugungi dashboard — foyda, ishlab
      // chiqarish bosqichlari alohida, tayyor mahsulot, oylik/qarz/zakaz.
      expect(find.text('Фойда'), findsOneWidget);
      expect(find.text(l.stageCutDone), findsOneWidget);
      expect(find.text(l.stagePackedDone), findsOneWidget);
      expect(find.text(l.readyStock), findsOneWidget);
      expect(find.text(l.overdueOrdersLabel), findsOneWidget);
      // Filiallar jadvali bosh sahifadan "Filiallar" bo'limiga ko'chdi.
      expect(find.text('Филиаллар бўйича иш'), findsNothing);
      // Filial nomi tepadagi tanlovda chiqadi.
      expect(find.text('1-филиал'), findsWidgets);
      // Bo'limlar ≡ menyuda: moliya hisoboti, ish yozish va filiallar.
      await tester.tap(find.byIcon(CupertinoIcons.line_horizontal_3));
      await tester.pumpAndSettle();
      expect(find.text(l.financeReport), findsOneWidget);
      expect(find.text(l.workWriteTitle), findsOneWidget);
      expect(find.text(l.branchesTitle), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('bos "Filiallar" sahifasi: filiallar bo‘yicha ish va jarayon', (
    tester,
  ) async {
    await _setSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      _app(const BranchesScreen(), Role.bos, demoStore: DemoStore()),
    );
    await tester.pumpAndSettle();
    final l = AppL10n.of(tester.element(find.byType(BranchesScreen)));
    expect(find.text('Филиаллар бўйича иш'), findsOneWidget);
    // Filial kartasida nomi va bosqichlar alohida.
    expect(find.text('1-филиал'), findsWidgets);
    expect(find.text(l.stageBichuv), findsOneWidget);
    expect(find.text(l.processTitle), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('GroupRow: katta qiymat 320dp da toshmaydi', (tester) async {
    await _setSize(tester, const Size(320, 640));
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildTheme(),
        home: Scaffold(
          body: Column(
            children: [
              GroupRow(
                icon: CupertinoIcons.money_dollar,
                title: 'Ҳисобланди',
                value: '123 456 789 012 345 сўм',
                onTap: () {},
              ),
              const GroupRow(title: 'Қолдиқ', value: '999 999 999 999 999'),
            ],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('Ҳисобланди'), findsOneWidget);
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
}) => ProviderScope(
  key: UniqueKey(),
  overrides: [
    authProvider.overrideWith(() => _TestAuth(kDemoUsers[role]!)),
    settingsProvider.overrideWith(() => _TestSettings(locale)),
    connectivityProvider.overrideWith((ref) => const Stream.empty()),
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
}
