import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/storage/settings.dart';
import 'package:drift/native.dart';
import 'package:miniboss/core/sync/sync_controller.dart';
import 'package:miniboss/data/local/database.dart';
import 'package:miniboss/data/local/database_provider.dart';
import 'package:miniboss/core/theme/app_theme.dart';
import 'package:miniboss/core/widgets/ui.dart';
import 'package:miniboss/data/demo/demo_store.dart';
import 'package:miniboss/features/auth/domain/user.dart';
import 'package:miniboss/features/auth/presentation/auth_controller.dart';
import 'package:miniboss/features/auth/presentation/login_screen.dart';
import 'package:miniboss/features/auth/presentation/pin_screen.dart';
import 'package:miniboss/features/buyurtma/presentation/order_detail_screen.dart';
import 'package:miniboss/features/buyurtma/presentation/orders_screen.dart';
import 'package:miniboss/features/hisobot/presentation/reports_screen.dart';
import 'package:miniboss/features/home/presentation/home_screen.dart';
import 'package:miniboss/features/ish_yozish/presentation/department_screen.dart';
import 'package:miniboss/features/ish_yozish/presentation/my_work_screen.dart';
import 'package:miniboss/features/ish_yozish/presentation/today_entries_screen.dart';
import 'package:miniboss/features/ish_yozish/domain/work_models.dart';
import 'package:miniboss/features/ish_yozish/presentation/work_screen.dart';
import 'package:miniboss/features/ombor/presentation/fabric_screen.dart';
import 'package:miniboss/features/oylik/presentation/my_salary_screen.dart';
import 'package:miniboss/features/oylik/presentation/salary_screen.dart';
import 'package:miniboss/features/profil/presentation/profile_screen.dart';
import 'package:miniboss/features/sotuv/presentation/sale_screen.dart';
import 'package:miniboss/features/sotuv/presentation/sales_screen.dart';
import 'package:miniboss/features/xodimlar/presentation/staff_screen.dart';
import 'package:miniboss/l10n/app_localizations.dart';

final _fonts =
    '${File(Platform.resolvedExecutable).parent.parent.parent.path}/material_fonts';

Future<void> _load(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(
      Future.value(ByteData.sublistView(File('$_fonts/$f').readAsBytesSync())),
    );
  }
  await loader.load();
}

void main() {
  setUpAll(() async {
    await _load('Roboto', [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
      'Roboto-Bold.ttf',
      'Roboto-Black.ttf',
    ]);
    await _load('MaterialIcons', ['MaterialIcons-Regular.otf']);
    for (final family in [
      'FlutterTest',
      'CupertinoSystemText',
      'CupertinoSystemDisplay',
    ]) {
      await _load(family, [
        'Roboto-Regular.ttf',
        'Roboto-Medium.ttf',
        'Roboto-Bold.ttf',
      ]);
    }
    final config = jsonDecode(
      File('.dart_tool/package_config.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final cupertino = (config['packages'] as List)
        .cast<Map<String, dynamic>>()
        .firstWhere((p) => p['name'] == 'cupertino_icons');
    final font = File.fromUri(
      Uri.parse('${cupertino['rootUri']}/assets/CupertinoIcons.ttf'),
    );
    final loader = FontLoader('packages/cupertino_icons/CupertinoIcons')
      ..addFont(Future.value(ByteData.sublistView(font.readAsBytesSync())));
    await loader.load();
  });

  final screens = <String, (Role?, Widget)>{
    '01_login': (null, const LoginScreen()),
    '02_pin': (Role.bos, const PinScreen(mode: PinMode.unlock)),
    '03_home_bos': (Role.bos, const HomeScreen()),
    '04_home_admin': (Role.admin, const HomeScreen()),
    '04b_home_boshqaruvchi': (Role.boshqaruvchi, const HomeScreen()),
    '05_home_sotuvchi': (Role.sotuvchi, const HomeScreen()),
    '06_home_tikuvchi': (Role.tikuvchi, const HomeScreen()),
    '07_work': (Role.admin, const WorkScreen()),
    '08_today': (Role.admin, const TodayEntriesScreen()),
    '09_department': (Role.bos, const DepartmentScreen(id: 3)),
    '09b_worker': (
      Role.boshqaruvchi,
      const WorkScreen(
        initialWorker: Worker(id: 11, fio: 'Жасур Тошматов', departmentId: 1),
      ),
    ),
    '10_mywork': (Role.tikuvchi, const MyWorkScreen()),
    '11_sale': (Role.bos, const SaleScreen()),
    '12_sales': (Role.bos, const SalesScreen()),
    '13_fabric': (Role.bos, const FabricScreen()),
    '14_salary': (Role.bos, const SalaryScreen()),
    '15_mysalary': (Role.tikuvchi, const MySalaryScreen()),
    '16_orders': (Role.bos, const OrdersScreen()),
    '17_order': (Role.bos, const OrderDetailScreen(id: 3)),
    '18_staff': (Role.bos, const StaffScreen()),
    '19_reports': (Role.bos, const ReportsScreen()),
    '20_profile': (Role.bos, const ProfileScreen()),
  };

  // Telefon skrinshot bilan solishtiriladi; kichik telefon va planshetlarda
  // faqat matn sig'may qolmasligi (overflow) tekshiriladi.
  const sizes = {
    '': Size(390, 844),
    ' [kichik telefon]': Size(360, 640),
    ' [planshet tik]': Size(800, 1280),
    ' [planshet yotiq]': Size(1280, 800),
  };
  for (final e in screens.entries) {
    for (final size in sizes.entries) {
      testWidgets('${e.key}${size.key}', (tester) async {
        tester.view.physicalSize = size.value;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final role = e.value.$1;
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authProvider.overrideWith(
                () => _Auth(role == null ? null : kDemoUsers[role]),
              ),
              settingsProvider.overrideWith(_Settings.new),
              connectivityProvider.overrideWith((ref) => const Stream.empty()),
              databaseProvider.overrideWith((ref) {
                final db = AppDatabase(NativeDatabase.memory());
                ref.onDispose(db.close);
                return db;
              }),
            ],
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: kLatn,
              theme: _theme(),
              localizationsDelegates: const [
                AppL10n.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppL10n.supportedLocales,
              builder: (context, child) => AppTextScale(child: child),
              home: e.value.$2,
            ),
          ),
        );
        await tester.pumpAndSettle(
          const Duration(milliseconds: 100),
          EnginePhase.sendSemanticsUpdate,
          const Duration(seconds: 5),
        );
        final tabletShot =
            size.key == ' [planshet yotiq]' &&
            const {
              '03_home_bos',
              '05_home_sotuvchi',
              '18_staff',
              '11_sale',
            }.contains(e.key);
        if (size.key.isNotEmpty && !tabletShot) return;
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            tabletShot ? 'shots/tablet/${e.key}.png' : 'shots/${e.key}.png',
          ),
        );
      });
    }
  }
}

class _Auth extends AuthController {
  _Auth(this.u);
  final AuthUser? u;

  @override
  AuthState build() =>
      u == null ? const AuthLoggedOut() : AuthLoggedIn(u!, demo: true);
}

class _Settings extends SettingsNotifier {
  @override
  AppSettings build() =>
      const AppSettings(locale: kLatn, baseUrl: 'http://localhost:8000');
}

ThemeData _theme() {
  final t = buildTheme();
  return t.copyWith(
    textTheme: t.textTheme.apply(fontFamily: 'Roboto'),
    primaryTextTheme: t.primaryTextTheme.apply(fontFamily: 'Roboto'),
  );
}
