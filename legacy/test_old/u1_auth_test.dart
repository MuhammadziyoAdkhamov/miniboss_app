import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/storage/settings.dart';
import 'package:miniboss/core/sync/sync_controller.dart';
import 'package:miniboss/core/theme/app_theme.dart';
import 'package:miniboss/data/demo/demo_store.dart';
import 'package:miniboss/data/local/database.dart';
import 'package:miniboss/data/local/database_provider.dart';
import 'package:miniboss/features/auth/domain/user.dart';
import 'package:miniboss/features/auth/presentation/auth_controller.dart';
import 'package:miniboss/features/auth/presentation/login_screen.dart';
import 'package:miniboss/features/auth/presentation/pin_screen.dart';
import 'package:miniboss/features/profil/presentation/profile_screen.dart';
import 'package:miniboss/l10n/app_localizations.dart';

void main() {
  testWidgets('logout with an unsent outbox item warns first', (tester) async {
    await _setSize(tester, const Size(390, 844));
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.enqueue('op-1', 'POST', '/sotuvlar', '{}');
    final auth = _TestAuth(kDemoUsers[Role.sotuvchi]!, demo: false);
    await tester.pumpWidget(_app(const ProfileScreen(), auth: auth, db: db));
    await tester.pumpAndSettle();

    final l = AppL10n.of(tester.element(find.byType(ProfileScreen)));
    final btn = find.text(l.logout);
    await tester.scrollUntilVisible(
      btn,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(btn);
    await tester.pumpAndSettle();
    expect(find.text(l.logoutUnsent(1)), findsOneWidget);
    expect(auth.loggedOut, isFalse);

    // Bekor qilinsa chiqilmaydi.
    await tester.tap(find.byType(CupertinoDialogAction).first);
    await tester.pumpAndSettle();
    expect(auth.loggedOut, isFalse);

    await tester.tap(btn);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CupertinoDialogAction).last);
    await tester.pumpAndSettle();
    expect(auth.loggedOut, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile shows outbox and own password rows for seller', (
    tester,
  ) async {
    await _setSize(tester, const Size(390, 844));
    await tester.pumpWidget(
      _app(const ProfileScreen(), auth: _TestAuth(kDemoUsers[Role.omborchi]!)),
    );
    await tester.pumpAndSettle();
    final l = AppL10n.of(tester.element(find.byType(ProfileScreen)));
    // Demo rejimida server yo'q: parol qatori ko'rinmaydi, navbat ko'rinadi.
    await tester.scrollUntilVisible(
      find.text(l.unsent),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text(l.unsent), findsOneWidget);
    expect(find.text(l.changePassword), findsNothing);
  });

  testWidgets('login with a bad phone shows the reason', (tester) async {
    await _setSize(tester, const Size(390, 844));
    final auth = _TestAuth(kDemoUsers[Role.sotuvchi]!, startLoggedOut: true);
    await tester.pumpWidget(_app(const LoginScreen(), auth: auth));
    await tester.pumpAndSettle();
    final l = AppL10n.of(tester.element(find.byType(LoginScreen)));

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '+99890123');
    await tester.enterText(fields.at(1), 'secret123');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    expect(find.text(l.loginPhoneInvalid), findsOneWidget);
    expect(auth.loginCalls, 0);

    await tester.enterText(fields.at(0), '+998901234567');
    await tester.enterText(fields.at(1), '');
    await tester.tap(find.text(l.loginBtn));
    await tester.pump();
    expect(find.text(l.loginPasswordEmpty), findsOneWidget);
    expect(auth.loginCalls, 0);

    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.text(l.loginBtn));
    await tester.pumpAndSettle();
    expect(auth.loginCalls, 1);
  });

  for (final mode in PinMode.values) {
    testWidgets('PIN screen ($mode) fits a 800x360 window', (tester) async {
      await _setSize(tester, const Size(800, 360));
      await tester.pumpWidget(
        _app(
          PinScreen(mode: mode),
          auth: _TestAuth(kDemoUsers[Role.sotuvchi]!),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final l = AppL10n.of(tester.element(find.byType(PinScreen)));
      final bottom = find.text(
        mode == PinMode.unlock ? l.pinForgot : l.pinSkip,
      );
      await tester.scrollUntilVisible(bottom, 100);
      expect(bottom.hitTestable(), findsOneWidget);
    });
  }
}

Future<void> _setSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app(Widget child, {required _TestAuth auth, AppDatabase? db}) =>
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        authProvider.overrideWith(() => auth),
        settingsProvider.overrideWith(_TestSettings.new),
        connectivityProvider.overrideWith((ref) => const Stream.empty()),
        if (db != null) databaseProvider.overrideWithValue(db),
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
  _TestAuth(this._u, {this.demo = true, this.startLoggedOut = false});
  final AuthUser _u;
  final bool demo;
  final bool startLoggedOut;
  bool loggedOut = false;
  int loginCalls = 0;

  @override
  AuthState build() =>
      startLoggedOut ? const AuthLoggedOut() : AuthLoggedIn(_u, demo: demo);

  @override
  Future<void> logout({bool keepOutbox = false}) async {
    loggedOut = true;
    state = const AuthLoggedOut();
  }

  @override
  Future<void> login(String phone, String password) async => loginCalls++;
}

class _TestSettings extends SettingsNotifier {
  @override
  AppSettings build() =>
      AppSettings(locale: kCyrl, baseUrl: 'http://localhost:8000');
}
