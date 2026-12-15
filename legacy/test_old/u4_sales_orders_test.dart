import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/storage/settings.dart';
import 'package:miniboss/core/sync/sync_controller.dart';
import 'package:miniboss/core/theme/app_theme.dart';
import 'package:miniboss/data/demo/demo_store.dart';
import 'package:miniboss/features/auth/domain/user.dart';
import 'package:miniboss/features/auth/presentation/auth_controller.dart';
import 'package:miniboss/features/buyurtma/domain/order_models.dart';
import 'package:miniboss/features/buyurtma/presentation/order_detail_screen.dart';
import 'package:miniboss/features/buyurtma/presentation/orders_screen.dart';
import 'package:miniboss/features/sotuv/domain/sale_models.dart';
import 'package:miniboss/features/sotuv/presentation/sale_screen.dart';
import 'package:miniboss/l10n/app_localizations.dart';

void main() {
  testWidgets('sotuv: rangsiz/razmersiz qoldiq tanlanadi va sotiladi', (
    tester,
  ) async {
    await _setSize(tester, const Size(390, 2400));
    final store = DemoStore();
    store.stock
      ..clear()
      ..addAll(const [
        StockRow(modelId: 901, typeId: 1, colorId: 1, sizeId: 2, quantity: 10),
        StockRow(modelId: 901, typeId: 1, quantity: 5),
        StockRow(modelId: 901, typeId: 2, colorId: 1, sizeId: 3, quantity: 7),
        StockRow(modelId: 901, typeId: 2, colorId: 1, quantity: 4),
      ]);
    await tester.pumpWidget(_app(const SaleScreen(), Role.admin, store));
    await tester.pumpAndSettle();
    // Admin qaysi filial sotayotganini tanlaydi.
    await tester.tap(find.text('1-филиал'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('901'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Кофта'));
    await tester.pumpAndSettle();
    // Rangli va rangsiz qator bor: rang avtomatik tanlanmaydi.
    expect(find.text('Кўк'), findsOneWidget);
    await tester.tap(find.text('Рангсиз'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Чорсу дўкон'));
    await tester.enterText(find.byType(TextField).first, '3');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сақлаш'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final sold = store.sales.last;
    expect(
      (sold.modelId, sold.typeId, sold.colorId, sold.sizeId),
      (901, 1, null, null),
    );
    expect(
      store.stock
          .where((r) => r.modelId == 901 && r.typeId == 1 && r.colorId == null)
          .single
          .quantity,
      2,
    );

    // Razmersiz: rang yagona (avtomatik), razmer — "Размерсиз".
    await tester.tap(find.text('901'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Иштон'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Размерсиз'));
    await tester.tap(find.text('Чорсу дўкон'));
    await tester.enterText(find.byType(TextField).first, '4');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Сақлаш'));
    await tester.pumpAndSettle();
    final sold2 = store.sales.last;
    expect((sold2.typeId, sold2.colorId, sold2.sizeId), (2, 1, null));
  });

  testWidgets('sotuv: katalogda yo‘q rang qulatmaydi', (tester) async {
    await _setSize(tester, const Size(390, 2000));
    final store = DemoStore();
    store.stock
      ..clear()
      ..add(const StockRow(modelId: 902, typeId: 1, colorId: 99, quantity: 3));
    await tester.pumpWidget(_app(const SaleScreen(), Role.bos, store));
    await tester.pumpAndSettle();
    await tester.tap(find.text('902'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('#99'), findsOneWidget);
    await tester.longPress(find.text('#99'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'zakaz formasi: o‘rtadagi rang qatori o‘chsa, qolganlari to‘g‘ri',
    (tester) async {
      await _setSize(tester, const Size(390, 1600));
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Builder(
              builder: (ctx) => TextButton(
                onPressed: () => showOrderForm(ctx),
                child: const Text('open'),
              ),
            ),
          ),
          Role.bos,
          DemoStore(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      final dropdowns = find.byType(DropdownButtonFormField<int>);
      for (final name in ['Оқ', 'Кўк', 'Қизил']) {
        await tester.tap(find.text('Ранг қўшиш'));
        await tester.pumpAndSettle();
        await tester.tap(dropdowns.last);
        await tester.pumpAndSettle();
        await tester.tap(find.text(name).last);
        await tester.pumpAndSettle();
      }
      List<int?> values() => [
        for (var i = 0; i < dropdowns.evaluate().length; i++)
          tester.state<FormFieldState<int>>(dropdowns.at(i)).value,
      ];
      expect(values(), [4, 1, 3]);
      await tester.tap(find.byIcon(CupertinoIcons.minus_circle_fill).at(1));
      await tester.pumpAndSettle();
      expect(values(), [4, 3]);
    },
  );

  testWidgets('zakaz: 255 belgili izoh toshib ketmaydi', (tester) async {
    await _setSize(tester, const Size(390, 1600));
    final store = DemoStore();
    store.orders.add(
      Order(
        id: 77,
        modelId: 1,
        plan: 10,
        ready: 0,
        sold: 0,
        status: OrderStatus.yangi,
        note: ('узун изоҳ ' * 26).substring(0, 255),
      ),
    );
    await tester.pumpWidget(
      _app(const OrderDetailScreen(id: 77), Role.bos, store),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget child, Role role, DemoStore demoStore) => ProviderScope(
  key: UniqueKey(),
  overrides: [
    authProvider.overrideWith(() => _TestAuth(kDemoUsers[role]!)),
    settingsProvider.overrideWith(() => _TestSettings(kCyrl)),
    connectivityProvider.overrideWith((ref) => const Stream.empty()),
    demoStoreProvider.overrideWithValue(demoStore),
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
  _TestSettings(this.locale);
  final Locale locale;

  @override
  AppSettings build() =>
      AppSettings(locale: locale, baseUrl: 'http://localhost:8000');
}
