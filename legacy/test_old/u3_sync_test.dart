import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/network/dio_provider.dart';
import 'package:miniboss/core/network/offline_cache_interceptor.dart';
import 'package:miniboss/core/sync/offline_writer.dart';
import 'package:miniboss/core/sync/sync_controller.dart';
import 'package:miniboss/core/sync/sync_service.dart';
import 'package:miniboss/core/theme/app_theme.dart';
import 'package:miniboss/data/local/database.dart';
import 'package:miniboss/data/local/database_provider.dart';
import 'package:miniboss/features/sync/presentation/outbox_screen.dart';
import 'package:miniboss/l10n/app_localizations.dart';

/// Javobni yo'lga qarab beradi; `online = false` bo'lsa ulanish xatosi.
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.reply);
  bool online = true;
  final Object? Function(RequestOptions o) reply;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (!online) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    return ResponseBody.fromString(
      jsonEncode(reply(options)),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _FakeSync extends SyncController {
  int requests = 0;

  @override
  SyncState build() => const SyncState();

  @override
  Future<void> requestSync() async => requests++;
}

final _serviceProvider = Provider((ref) => SyncService(ref));

ProviderContainer _container(AppDatabase db, _FakeAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..httpClientAdapter = adapter;
  final c = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      dioProvider.overrideWithValue(dio),
      syncProvider.overrideWith(_FakeSync.new),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('navbat bo\'sh: to\'g\'ri yuboriladi', () async {
    final adapter = _FakeAdapter((_) => {'id': 5});
    final c = _container(db, adapter);
    final r = await c.read(offlineWriterProvider).send(
      'PUT',
      '/ish-yozuvlari/5',
      {'soni': 3},
    );
    expect(r, isA<Sent>());
    expect(adapter.requests, hasLength(1));
    expect(await db.pendingOutbox(), isEmpty);
  });

  test('navbatda eski amal bor: yangisi ham navbatga, tarmoqqa emas', () async {
    final adapter = _FakeAdapter((_) => {'id': 5});
    final c = _container(db, adapter);
    await db.enqueue('old', 'PUT', '/ish-yozuvlari/5', '{"soni":1}');

    final r = await c.read(offlineWriterProvider).send(
      'PUT',
      '/ish-yozuvlari/5',
      {'soni': 3},
    );

    expect(r, isA<Queued>());
    expect(adapter.requests, isEmpty);
    final ops = await db.pendingOutbox();
    expect(ops.map((o) => o.opId).first, 'old');
    expect(ops, hasLength(2));
    expect(jsonDecode(ops.last.body!), {'soni': 3});
    expect((c.read(syncProvider.notifier) as _FakeSync).requests, 1);
  });

  test('internet yo\'q: navbatga tushadi', () async {
    final adapter = _FakeAdapter((_) => null)..online = false;
    final c = _container(db, adapter);
    final r = await c.read(offlineWriterProvider).send('POST', '/sotuvlar', {
      'uuid': 'x',
    });
    expect(r, isA<Queued>());
    expect(await db.pendingOutbox(), hasLength(1));
  });

  test('push: buzuq javob xato tashlamaydi', () async {
    final adapter = _FakeAdapter((_) => 'not a map');
    final c = _container(db, adapter);
    await db.enqueue('a', 'POST', '/sotuvlar', '{}');
    await c.read(_serviceProvider).push();
    expect(await db.pendingOutbox(), hasLength(1));

    final bad = _FakeAdapter(
      (_) => {
        'natijalar': [
          'x',
          {'id': 1},
          {'holat': 'ok'},
        ],
      },
    );
    await _container(db, bad).read(_serviceProvider).push();
    expect(await db.pendingOutbox(), hasLength(1));
  });

  test('push: qayta yuborilgan DELETE 404 — muvaffaqiyat', () async {
    final adapter = _FakeAdapter(
      (_) => {
        'natijalar': [
          {
            'id': 'del',
            'holat': 'rad_etildi',
            'status_code': 404,
            'javob': {'detail': 'Topilmadi'},
          },
          {
            'id': 'put',
            'holat': 'rad_etildi',
            'status_code': 404,
            'javob': {'detail': 'Topilmadi'},
          },
        ],
      },
    );
    final c = _container(db, adapter);
    await db.enqueue('del', 'DELETE', '/ish-yozuvlari/9', null);
    await db.enqueue('put', 'PUT', '/ish-yozuvlari/9', '{}');
    await c.read(_serviceProvider).push();
    final all = await db.watchOutbox().first;
    expect(all.map((o) => (o.opId, o.status)), [('put', 'rad_etildi')]);
  });

  test('pull: yana_bor bo\'lsa ham kursor kelmasa to\'xtaydi', () async {
    final adapter = _FakeAdapter(
      (_) => {
        'yana_bor': true,
        'keyingi_kursor': null,
        'jadvallar': {
          'modellar': [
            {'id': '7', 'nomi': 'A'},
            {'id': 8, 'nomi': 'B'},
            {'nomi': 'id yo\'q'},
          ],
        },
        'ochirilganlar': {
          'modellar': ['8', 'x'],
        },
      },
    );
    final c = _container(db, adapter);
    await c.read(_serviceProvider).pull();
    expect(adapter.requests, hasLength(1));
    final rows = await db.rowsOf('modellar');
    expect(rows.map((r) => r.rowId), [7]);
  });

  test('pull: tarmoq bo\'lmasa jim qaytadi', () async {
    final adapter = _FakeAdapter((_) => null)..online = false;
    await _container(db, adapter).read(_serviceProvider).pull();
  });

  test('kesh kaliti foydalanuvchiga bog\'liq', () async {
    Object? user = 1;
    final i = OfflineCacheInterceptor(() => db, userId: () => user);
    final o = RequestOptions(path: '/bolimlar', baseUrl: 'https://e.test');
    final k1 = i.keyFor(o);
    user = 2;
    expect(i.keyFor(o), isNot(k1));

    // Oxirgi foydalanuvchining javobi boshqasiga offline ko'rsatilmaydi.
    final adapter = _FakeAdapter((_) => [1]);
    final dio = Dio(BaseOptions(baseUrl: 'https://e.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(i);
    user = 1;
    await dio.get<dynamic>('/bolimlar');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    adapter.online = false;
    expect((await dio.get<dynamic>('/bolimlar')).data, [1]);
    user = 2;
    await expectLater(
      dio.get<dynamic>('/bolimlar'),
      throwsA(isA<DioException>()),
    );
  });

  testWidgets('navbat: nomi tushunarli, o\'chirish tasdiq so\'raydi', (
    tester,
  ) async {
    await tester.runAsync(
      () => db.enqueue('s1', 'POST', '/sotuvlar', '{"uuid":"x"}'),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(db),
          syncProvider.overrideWith(_FakeSync.new),
        ],
        child: MaterialApp(
          locale: const Locale.fromSubtags(
            languageCode: 'uz',
            scriptCode: 'Cyrl',
          ),
          theme: buildTheme(),
          localizationsDelegates: const [
            AppL10n.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppL10n.supportedLocales,
          home: const OutboxScreen(),
        ),
      ),
    );
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pumpAndSettle();
    final l = AppL10n.of(tester.element(find.byType(OutboxScreen)));
    expect(find.text('${l.sales} · ${l.add}'), findsOneWidget);
    expect(find.text('/sotuvlar'), findsNothing);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l.delete).last);
    await tester.pumpAndSettle();
    expect(find.byType(CupertinoAlertDialog), findsOneWidget);
    expect(find.text(l.deleteQuestion), findsOneWidget);

    // Bekor qilinsa yozuv qoladi.
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    final left = await tester.runAsync(() => db.pendingOutbox());
    expect(left, hasLength(1));

    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
