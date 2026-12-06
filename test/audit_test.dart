import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/storage/settings.dart';
import 'package:miniboss/core/sync/sync_controller.dart';
import 'package:miniboss/core/theme/app_theme.dart';
import 'package:miniboss/data/demo/demo_store.dart';
import 'package:miniboss/features/audit/data/audit_repository.dart';
import 'package:miniboss/features/audit/domain/audit_models.dart';
import 'package:miniboss/features/audit/presentation/audit_screen.dart';
import 'package:miniboss/features/auth/domain/user.dart';
import 'package:miniboss/features/auth/presentation/auth_controller.dart';
import 'package:miniboss/l10n/app_localizations.dart';

const _at = '2026-12-05T09:30:00Z';

void main() {
  test('AuditOut JSON → AuditEntry', () {
    final changed = AuditEntry.fromJson({
      'id': 512,
      'foydalanuvchi_id': 3,
      'fio': 'Али Валиев',
      'amal': 'ozgartirish',
      'jadval': 'ish_yozuvlari',
      'yozuv_id': 77,
      'eski_qiymat': {'soni': 10, 'izoh': 'Кофта'},
      'yangi_qiymat': {'soni': 12, 'izoh': 'Кофта'},
      'ip_manzil': '10.0.0.1',
      'yaratilgan': _at,
    });
    expect(changed.id, 512);
    expect(changed.fio, 'Али Валиев');
    expect(changed.action, 'ozgartirish');
    expect(changed.table, 'ish_yozuvlari');
    expect(changed.at, DateTime.utc(2026, 12, 5, 9, 30).toLocal());
    expect(changed.at.isUtc, isFalse);
    expect(changed.changedKeys, ['soni']);

    final failedLogin = AuditEntry.fromJson({
      'id': 7,
      'foydalanuvchi_id': null,
      'fio': null,
      'amal': 'kirish_xato',
      'jadval': null,
      'yozuv_id': null,
      'eski_qiymat': null,
      'yangi_qiymat': null,
      'ip_manzil': null,
      'yaratilgan': _at,
    });
    expect(failedLogin.fio, isNull);
    expect(failedLogin.table, isNull);
    expect(failedLogin.before, isNull);
    expect(failedLogin.after, isNull);
    expect(failedLogin.hasValues, isFalse);
    expect(failedLogin.changedKeys, isEmpty);

    final added = AuditEntry.fromJson({
      'id': 8,
      'foydalanuvchi_id': 1,
      'fio': 'Бошлиқ',
      'amal': 'qoshish',
      'jadval': 'sotuvlar',
      'yozuv_id': 9,
      'eski_qiymat': null,
      'yangi_qiymat': {'soni': 5, 'izoh': null},
      'ip_manzil': null,
      'yaratilgan': _at,
    });
    expect(added.before, isNull);
    expect(added.changedKeys, ['soni', 'izoh']);
  });

  testWidgets('demo rejimida: "Ҳали ўзгариш йўқ"', (tester) async {
    await _setSize(tester);
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();
    final l = AppL10n.of(tester.element(find.byType(AuditScreen)));
    expect(find.text(l.auditEmpty), findsOneWidget);
    expect(find.text(l.loadMore), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('qatorlar, oldin/keyin oynasi va "Яна кўрсатиш"', (tester) async {
    await _setSize(tester);
    final repo = _FakeRepo();
    await tester.pumpWidget(_app(repo: repo));
    await tester.pumpAndSettle();
    final l = AppL10n.of(tester.element(find.byType(AuditScreen)));

    expect(
      find.text('${l.auditChanged} · ${l.workWriteTitle}'),
      findsOneWidget,
    );
    await tester.tap(find.text('${l.auditChanged} · ${l.workWriteTitle}'));
    await tester.pumpAndSettle();
    expect(find.text(l.auditBefore), findsOneWidget);
    expect(find.text(l.auditAfter), findsOneWidget);
    expect(find.text('soni: 10', findRichText: true), findsOneWidget);
    expect(find.text('soni: 12', findRichText: true), findsOneWidget);
    expect(find.textContaining('izoh', findRichText: true), findsNothing);
    Navigator.of(tester.element(find.text(l.auditBefore))).pop();
    await tester.pumpAndSettle();

    final more = find.text(l.loadMore);
    await tester.scrollUntilVisible(
      more,
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(repo.calls, [null, 1000 - auditPageSize + 1]);
    expect(find.text(l.loadMore), findsNothing);
    expect(find.text('${l.auditDeleted} · ${l.salesReport}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _FakeRepo implements AuditRepository {
  final calls = <int?>[];

  AuditEntry _entry(
    int id,
    String action, {
    String? table,
    Map<String, dynamic>? before,
    Map<String, dynamic>? after,
  }) => AuditEntry(
    id: id,
    fio: 'Али Валиев',
    action: action,
    table: table,
    before: before,
    after: after,
    at: DateTime.utc(2026, 12, 5, 9, 30).toLocal(),
  );

  @override
  Future<List<AuditEntry>> page({int? olderThan}) async {
    calls.add(olderThan);
    if (olderThan != null) {
      return [
        _entry(10, 'ochirish', table: 'sotuvlar', before: {'soni': 3}),
      ];
    }
    return [
      _entry(
        1000,
        'ozgartirish',
        table: 'ish_yozuvlari',
        before: {'soni': 10, 'izoh': 'Кофта'},
        after: {'soni': 12, 'izoh': 'Кофта'},
      ),
      for (var i = 1; i < auditPageSize; i++) _entry(1000 - i, 'kirish'),
    ];
  }
}

Future<void> _setSize(WidgetTester tester) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Widget _app({AuditRepository? repo}) => ProviderScope(
  overrides: [
    authProvider.overrideWith(() => _TestAuth(kDemoUsers[Role.bos]!)),
    settingsProvider.overrideWith(_TestSettings.new),
    connectivityProvider.overrideWith((ref) => const Stream.empty()),
    if (repo != null) auditRepositoryProvider.overrideWithValue(repo),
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
    home: const AuditScreen(),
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
      AppSettings(locale: kCyrl, baseUrl: 'http://localhost:8000');
}
