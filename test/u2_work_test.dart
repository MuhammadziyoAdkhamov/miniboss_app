import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/network/api_exception.dart';
import 'package:miniboss/core/storage/settings.dart';
import 'package:miniboss/core/sync/sync_controller.dart';
import 'package:miniboss/core/theme/app_theme.dart';
import 'package:miniboss/core/utils/format.dart';
import 'package:miniboss/data/demo/demo_store.dart';
import 'package:miniboss/data/local/database.dart';
import 'package:miniboss/features/auth/domain/user.dart';
import 'package:miniboss/features/auth/presentation/auth_controller.dart';
import 'package:miniboss/features/ish_yozish/data/work_repository.dart';
import 'package:miniboss/features/ish_yozish/domain/work_models.dart';
import 'package:miniboss/features/ish_yozish/presentation/work_screen.dart';
import 'package:miniboss/l10n/app_localizations.dart';

OutboxData _op(
  int seq,
  String method,
  String path,
  Map<String, Object?>? body, {
  String status = 'kutmoqda',
}) => OutboxData(
  seq: seq,
  opId: 'op$seq',
  method: method,
  path: path,
  body: body == null ? null : jsonEncode(body),
  status: status,
  createdAt: 1000 * seq,
);

WorkEntry _e(int id, int qty, {int worker = 31, String? note}) => WorkEntry(
  id: id,
  date: DateTime(2026, 12, 5),
  workerId: worker,
  departmentId: 3,
  modelId: 1,
  typeId: 1,
  quantity: qty,
  note: note,
);

void main() {
  final today = DateTime(2026, 12, 6);

  group('navbatdagi PUT/DELETE', () {
    final outbox = [
      _op(1, 'PUT', '/ish-yozuvlari/10', {'soni': 7}),
      _op(2, 'DELETE', '/ish-yozuvlari/11', null),
      _op(3, 'PUT', '/ish-yozuvlari/12', {'izoh': 'yangi'}),
      _op(4, 'PUT', '/ish-yozuvlari/13', {'soni': 9}, status: 'rad_etildi'),
      _op(5, 'POST', '/ish-yozuvlari', {
        'uuid': 'a',
        'ishchi_id': 31,
        'bolim_id': 3,
        'model_id': 1,
        'tur_id': 2,
        'soni': 4,
        'sana': '2026-12-05',
      }),
    ];

    test('ro‘yxatda yangi son ko‘rinadi, o‘chirilgani yo‘q', () {
      final edits = pendingWorkEdits(outbox);
      final list = applyWorkEdits([
        _e(10, 3),
        _e(11, 5),
        _e(12, 6, note: 'eski'),
        _e(13, 2),
      ], edits);
      expect(list.map((e) => (e.id, e.quantity, e.note)), [
        (10, 7, null),
        (12, 6, 'yangi'),
        (13, 2, null),
      ]);
    });

    test('navbatdagi yangi yozuv o‘z sanasi bilan; PUT/DELETE kuzatiladi', () {
      final pending = pendingWorkEntries(outbox, today: today);
      expect(pending.single.date, DateTime(2026, 12, 5));
      expect(pending.single.quantity, 4);
      expect(isPendingWorkOp(outbox[0]), isTrue);
      expect(isPendingWorkOp(outbox[1]), isTrue);
      expect(isPendingWorkOp(outbox[3]), isFalse);
      expect(
        isPendingWorkOp(
          _op(6, 'PUT', '/ish-yozuvlari/10/marker', const {'x': 1}),
        ),
        isFalse,
      );
    });

    test('bo‘lim hisobi tahrir va o‘chirishga moslanadi', () {
      const dept = Department(3, 'Тикув');
      const day = DepartmentDay(
        department: dept,
        total: 14,
        workers: [
          WorkerDay(
            worker: Worker(id: 31, fio: 'A', departmentId: 3),
            quantity: 8,
          ),
          WorkerDay(
            worker: Worker(id: 32, fio: 'B', departmentId: 3),
            quantity: 6,
          ),
        ],
      );
      final adjusted = departmentDayWithEdits(day, [
        _e(10, 3),
        _e(9, 5),
        _e(11, 6, worker: 32),
      ], pendingWorkEdits(outbox));
      expect(adjusted.total, 12);
      expect(adjusted.workers.map((w) => (w.worker.id, w.quantity)), [
        (31, 12),
      ]);
    });
  });

  test('demo: noma’lum bo‘lim — 404', () async {
    final repo = DemoWorkRepository((
      store: DemoStore(),
      notify: () {},
    ), kDemoUsers[Role.bos]);
    await expectLater(
      repo.departmentDay(999),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 404)),
    );
  });

  testWidgets(
    'faqat son o‘zgarsa izoh saqlanadi, yozuv almashtirilmaydi; qo‘shish',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = DemoStore();
      final day = tashkentToday();
      store.entries.removeWhere((e) => e.workerId == 31 && e.date == day);
      // Eski yozuv: turi Кофта (1), qism nomi izohda — "Иштон" (2).
      store.entries.add(
        WorkEntry(
          id: 9101,
          date: day,
          workerId: 31,
          departmentId: 3,
          modelId: 1,
          typeId: 1,
          colorId: 2,
          quantity: 17,
          recordedAt: DateTime.now(),
          note: 'Иштон',
          writerId: kDemoManager1.id,
        ),
      );
      await tester.pumpWidget(
        _app(
          const WorkScreen(
            initialWorker: Worker(
              id: 31,
              fio: 'Малика Каримова',
              departmentId: 3,
            ),
          ),
          Role.bos,
          store,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('17 та'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, '12');
      await tester.pump();
      await tester.tap(find.text('Сақлаш').last);
      await tester.pumpAndSettle();
      final edited = store.entries.singleWhere((e) => e.id == 9101);
      expect((edited.quantity, edited.typeId, edited.note), (12, 1, 'Иштон'));
      expect(find.text('12 та'), findsOneWidget);

      // Yangi yozuv qo'shish.
      await tester.tap(find.byIcon(CupertinoIcons.add).first);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Костюм'),
        ),
      );
      await tester.pump();
      await tester.enterText(find.byType(TextField).last, '3');
      await tester.pump();
      await tester.tap(find.text('Сақлаш').last);
      await tester.pumpAndSettle();
      if (find.text('Барибир ёзиш').evaluate().isNotEmpty) {
        await tester.tap(find.text('Барибир ёзиш'));
        await tester.pumpAndSettle();
      }
      final added = store.entries.last;
      expect((added.workerId, added.typeId, added.quantity), (31, 3, 3));
      expect(added.note == null || added.note!.isEmpty, isTrue);
      expect(tester.takeException(), isNull);
    },
  );
}

Widget _app(Widget child, Role role, DemoStore store) => ProviderScope(
  key: UniqueKey(),
  overrides: [
    authProvider.overrideWith(() => _TestAuth(kDemoUsers[role]!)),
    settingsProvider.overrideWith(_TestSettings.new),
    connectivityProvider.overrideWith((ref) => const Stream.empty()),
    demoStoreProvider.overrideWithValue(store),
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
      AppSettings(locale: kCyrl, baseUrl: 'http://localhost:8000');
}
