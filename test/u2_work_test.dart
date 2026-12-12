import 'dart:convert';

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
import 'package:miniboss/features/catalog/data/piece_rate_repository.dart';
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

  group('"+" bilan bir xil qism va rang birlashadi', () {
    final day = DateTime(2026, 12, 12);
    WorkEntry entry(
      int id,
      int qty, {
      int type = 1,
      int? color = 1,
      String? note = progressMark,
      DateTime? date,
      bool pending = false,
      int? orderId,
      int? writer,
      CutDetails? cut,
    }) => WorkEntry(
      id: id,
      date: date ?? day,
      workerId: 31,
      departmentId: 3,
      modelId: 1,
      typeId: type,
      colorId: color,
      quantity: qty,
      note: note,
      pending: pending,
      orderId: orderId,
      writerId: writer,
      cut: cut,
    );
    WorkDraft draft(
      int qty, {
      int type = 1,
      int? color = 1,
      String note = progressMark,
      String? cutGroup,
    }) => WorkDraft(
      workerId: 31,
      departmentId: 3,
      modelId: 1,
      typeId: type,
      colorId: color,
      quantity: qty,
      note: note,
      cutGroup: cutGroup,
    );

    test('shu qism, rang va holat — mavjud yozuv topiladi', () {
      final list = [entry(5, 30, type: 2), entry(7, 30)];
      expect(mergeTarget(list, draft(90), day: day)?.id, 7);
    });

    test('boshqa rang yoki qism — yangi yozuv', () {
      final list = [entry(7, 30)];
      expect(mergeTarget(list, draft(90, color: 2), day: day), isNull);
      expect(mergeTarget(list, draft(90, type: 2), day: day), isNull);
      expect(mergeTarget(list, draft(90, color: null), day: day), isNull);
    });

    test('qabul qilingani va jarayondagisi birlashmaydi', () {
      final accepted = [entry(7, 30, note: null)];
      expect(mergeTarget(accepted, draft(90), day: day), isNull);
      final busy = [entry(7, 30)];
      expect(mergeTarget(busy, draft(90, note: ''), day: day), isNull);
    });

    test(
      'navbatdagi, boshqa kun, boshqa zakaz, izoh, bichuv — birlashmaydi',
      () {
        for (final e in [
          entry(-3, 30, pending: true),
          entry(7, 30, date: DateTime(2026, 12, 11)),
          entry(7, 30, orderId: 4),
          entry(7, 30, note: '$progressMark $userNoteMark tez'),
          entry(7, 30, cut: const CutDetails(layers: 5)),
        ]) {
          expect(mergeTarget([e], draft(90), day: day), isNull);
        }
        expect(
          mergeTarget([entry(7, 30)], draft(90, cutGroup: 'k1'), day: day),
          isNull,
        );
      },
    );

    test('boshqaruvchi faqat o‘zi yozganiga qo‘shadi', () {
      final list = [entry(7, 30, writer: 2)];
      expect(mergeTarget(list, draft(90), day: day, writerId: 3), isNull);
      expect(mergeTarget(list, draft(90), day: day, writerId: 2)?.id, 7);
    });

    test('takror yozuvlar sonini o‘zgartirish: farq eng yangisiga', () {
      final part = [entry(7, 30), entry(9, 90)];
      expect(splitPartQty(part, 120), isEmpty);
      expect(splitPartQty(part, 150), {9: 120});
      expect(splitPartQty(part, 100), {9: 70});
      expect(splitPartQty(part, 20), {9: null, 7: 20});
      expect(splitPartQty([entry(7, 30)], 45), {7: 45});
    });
  });

  testWidgets('kartadagi "+": bir xil qism va rang bitta yozuvga qo‘shiladi', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = DemoStore()..orders.clear();
    final day = tashkentToday();
    store.entries.removeWhere((e) => e.workerId == 31 && e.date == day);
    WorkEntry mine(int id, int qty) => WorkEntry(
      id: id,
      date: day,
      workerId: 31,
      departmentId: 3,
      modelId: 1,
      typeId: 1,
      colorId: 1,
      quantity: qty,
      recordedAt: DateTime.now(),
      note: progressMark,
      writerId: kDemoManager1.id,
    );
    store.entries.add(mine(9201, 30));
    // Oldingi bosqichlar (Бичув, Аверлок) bergani: tikuvda qoldiq yetsin.
    for (final (id, dept, color) in [
      (9301, 1, 1),
      (9302, 1, 2),
      (9303, 2, 1),
      (9304, 2, 2),
    ]) {
      store.entries.add(
        WorkEntry(
          id: id,
          date: day.subtract(const Duration(days: 1)),
          workerId: 11,
          departmentId: dept,
          modelId: 1,
          typeId: 1,
          colorId: color,
          quantity: 2000,
        ),
      );
    }
    List<WorkEntry> busy() => [
      for (final e in store.entries)
        if (e.workerId == 31 && e.date == day && e.inProgress) e,
    ];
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

    Future<void> addVia(String part, int qty, {String? color}) async {
      await tester.tap(find.byTooltip('Иш қўшиш').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text(part).last);
      if (color != null) {
        // Kartaning rangi (Кўк) oldindan tanlangan — boshqasiga almashadi.
        await tester.tap(find.text('Кўк').last);
        await tester.tap(find.text(color).last);
      }
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, '$qty');
      await tester.pump();
      await tester.tap(find.text('Жараёнда').last);
      await tester.pumpAndSettle();
    }

    // Кофта · Кўк 30 + 90 → bitta yozuv, 120 та.
    await addVia('Кофта', 90);
    expect(busy().map((e) => (e.id, e.typeId, e.colorId, e.quantity)), [
      (9201, 1, 1, 120),
    ]);
    expect(find.text('120 та'), findsOneWidget);

    // Boshqa rang — yangi yozuv.
    await addVia('Кофта', 10, color: 'Қора');
    expect(
      busy().map((e) => (e.typeId, e.colorId, e.quantity)),
      unorderedEquals([(1, 1, 120), (1, 2, 10)]),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('eski takrorlar bitta kartada; sonini o‘zgartirish ikki barobar '
      'qilmaydi', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final store = DemoStore()..orders.clear();
    final day = tashkentToday();
    store.entries.removeWhere((e) => e.workerId == 31 && e.date == day);
    for (final (id, qty) in [(9401, 30), (9402, 90)]) {
      store.entries.add(
        WorkEntry(
          id: id,
          date: day,
          workerId: 31,
          departmentId: 3,
          modelId: 1,
          typeId: 1,
          colorId: 1,
          quantity: qty,
          recordedAt: DateTime.now(),
          note: progressMark,
          writerId: kDemoManager1.id,
        ),
      );
    }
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
    // 30 + 90 — bitta karta, 120 та.
    expect(find.text('120 та'), findsOneWidget);
    await tester.tap(find.byTooltip('Сонини ўзгартириш'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '150');
    await tester.tap(find.text('Сақлаш').last);
    await tester.pumpAndSettle();
    final qty = {
      for (final e in store.entries)
        if (e.id == 9401 || e.id == 9402) e.id: e.quantity,
    };
    expect(qty, {9401: 30, 9402: 120});
    expect(find.text('150 та'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
    'holat almashsa (Жараёнда ↔ Қабул қилинди) turi va izohi saqlanadi',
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
      // Tayyor yozuv "Қабул қилинди" bo'limida.
      await tester.tap(find.textContaining('Қабул қилинди ('));
      await tester.pumpAndSettle();
      await tester.tap(find.text('17 та'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Жараёнда'));
      await tester.pumpAndSettle();
      var edited = store.entries.singleWhere((e) => e.id == 9101);
      expect(edited.inProgress, isTrue);
      expect((edited.quantity, edited.typeId, edited.note), (17, 1, 'Иштон'));

      // Qaytib "Қабул қилинди": belgi olinadi, izoh joyida.
      await tester.tap(find.textContaining('Жараёнда ('));
      await tester.pumpAndSettle();
      await tester.tap(find.text('17 та'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Қабул қилинди').last);
      await tester.pumpAndSettle();
      // Qabul qilishda "Nechtasi brak?" so'raladi: 0 bilan tasdiqlanadi.
      await tester.tap(find.text('Сақлаш').last);
      await tester.pumpAndSettle();
      edited = store.entries.singleWhere((e) => e.id == 9101);
      expect(edited.inProgress, isFalse);
      expect((edited.quantity, edited.typeId, edited.note), (17, 1, 'Иштон'));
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
    // Ishbay narx so'ralmasin (testda server yo'q).
    ratesAllowedProvider.overrideWith((ref) async => false),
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
