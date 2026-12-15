// Har bir rol bilan ilovadagi har bir sahifani (haqiqiy router orqali) ochib
// ko'radi: xato (exception, overflow) chiqmasligi kerak. Telefon va keng ekran.
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:miniboss/core/router/app_router.dart';
import 'package:miniboss/core/storage/settings.dart';
import 'package:miniboss/core/sync/sync_controller.dart';
import 'package:miniboss/core/theme/app_theme.dart';
import 'package:miniboss/data/demo/demo_store.dart';
import 'package:miniboss/features/auth/domain/user.dart';
import 'package:miniboss/features/auth/presentation/auth_controller.dart';
import 'package:miniboss/l10n/app_localizations.dart';

const _paths = [
  Routes.home,
  Routes.work,
  Routes.todayEntries,
  '/bolim/3',
  Routes.myWork,
  Routes.sale,
  Routes.sales,
  Routes.customers,
  Routes.fabric,
  Routes.expenses,
  Routes.salary,
  Routes.mySalary,
  Routes.orders,
  '/buyurtmalar/3',
  Routes.staff,
  Routes.reports,
  Routes.finance,
  Routes.photos,
  Routes.permissions,
  Routes.passwords,
  Routes.audit,
  Routes.profile,
  // Routes.outbox — drift oqimi test muhitida javob bermaydi (pumpAndSettle osiladi).
  Routes.cutting,
  Routes.sewing,
  Routes.packaging,
  Routes.models,
];

class _Auth extends AuthController {
  _Auth(this.u);
  final AuthUser u;
  @override
  AuthState build() => AuthLoggedIn(u, demo: true);
}

class _Settings extends SettingsNotifier {
  @override
  AppSettings build() =>
      const AppSettings(locale: kCyrl, baseUrl: 'http://localhost:8000');
}

void main() {
  for (final role in Role.values) {
    for (final size in const [Size(390, 844), Size(1000, 800)]) {
      testWidgets('hamma sahifa: ${role.name} ${size.width.toInt()}', (
        tester,
      ) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        SharedPreferences.setMockInitialValues({});
        final prefs = await SharedPreferences.getInstance();
        final container = ProviderContainer(
          overrides: [
            sharedPrefsProvider.overrideWithValue(prefs),
            authProvider.overrideWith(() => _Auth(kDemoUsers[role]!)),
            settingsProvider.overrideWith(_Settings.new),
            connectivityProvider.overrideWith((ref) => const Stream.empty()),
          ],
        );
        addTearDown(container.dispose);
        final router = container.read(routerProvider);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              locale: kCyrl,
              theme: buildTheme(),
              localizationsDelegates: const [
                AppL10n.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppL10n.supportedLocales,
              routerConfig: router,
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final p in _paths) {
          router.go(p);
          await tester.pumpAndSettle();
          final e = tester.takeException();
          expect(e, isNull, reason: '${role.name} $p: $e');
        }
      });
    }
  }
}
