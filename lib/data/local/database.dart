import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart';

part 'database.g.dart';

/// /sync/pull dagi har bir yozuv: jadval nomi + server id + JSON.
class SyncRows extends Table {
  TextColumn get entity => text()();
  IntColumn get rowId => integer()();
  TextColumn get json => text()();

  @override
  Set<Column> get primaryKey => {entity, rowId};
}

/// Offline navbat (outbox): tartib bilan yuboriladi.
class Outbox extends Table {
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get opId => text().unique()();
  TextColumn get method => text()();
  TextColumn get path => text()();
  TextColumn get body => text().nullable()();
  TextColumn get status => text().withDefault(const Constant('kutmoqda'))();
  TextColumn get error => text().nullable()();
  IntColumn get createdAt => integer()();
}

class Meta extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [SyncRows, Outbox, Meta])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e])
    : super(
        e ??
            driftDatabase(
              name: 'miniboss',
              web: kIsWeb
                  ? DriftWebOptions(
                      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                      driftWorker: Uri.parse('drift_worker.js'),
                    )
                  : null,
            ),
      );

  @override
  int get schemaVersion => 1;

  /// Sxema o'zgarganda faqat QO'SHILADI (yangi jadval/ustun): Outbox (yuborilmagan
  /// yozuvlar) hech qachon o'chirilmaydi. Keyingi versiya shu yerga qo'shiladi.
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {},
  );

  Stream<List<SyncRow>> watchTable(String table) =>
      (select(syncRows)..where((r) => r.entity.equals(table))).watch();

  Future<List<SyncRow>> rowsOf(String table) =>
      (select(syncRows)..where((r) => r.entity.equals(table))).get();

  Future<void> upsertRows(String table, Iterable<(int, String)> rows) => batch((
    b,
  ) {
    b.insertAllOnConflictUpdate(
      syncRows,
      rows.map(
        (r) => SyncRowsCompanion.insert(entity: table, rowId: r.$1, json: r.$2),
      ),
    );
  });

  Future<void> deleteRows(String table, Iterable<int> ids) => (delete(
    syncRows,
  )..where((r) => r.entity.equals(table) & r.rowId.isIn(ids))).go();

  Future<String?> getMeta(String key) async => (await (select(
    meta,
  )..where((m) => m.key.equals(key))).getSingleOrNull())?.value;

  Future<void> setMeta(String key, String value) =>
      into(meta)
          .insertOnConflictUpdate(MetaCompanion.insert(key: key, value: value));

  Future<void> enqueue(String opId, String method, String path, String? body) =>
      into(outbox).insert(
        OutboxCompanion.insert(
          opId: opId,
          method: method,
          path: path,
          body: Value(body),
          createdAt: DateTime.now().millisecondsSinceEpoch,
        ),
      );

  Stream<List<OutboxData>> watchOutbox() =>
      (select(outbox)..orderBy([(o) => OrderingTerm.asc(o.seq)])).watch();

  /// Navbatdagi hamma amal soni (kutayotgan + rad etilgan), bir martalik.
  Future<int> outboxCount() async => (await select(outbox).get()).length;

  Future<List<OutboxData>> pendingOutbox() =>
      (select(outbox)
            ..where((o) => o.status.equals('kutmoqda'))
            ..orderBy([(o) => OrderingTerm.asc(o.seq)])
            ..limit(200))
          .get();

  /// Bitta endpoint uchun barcha kutayotgan amallar (limitsiz) — masalan,
  /// qoldiqdan navbatdagi sotuvlarni ayirish uchun.
  Future<List<OutboxData>> pendingOpsFor(String method, String path) =>
      (select(outbox)
            ..where(
              (o) =>
                  o.status.equals('kutmoqda') &
                  o.method.equals(method) &
                  o.path.equals(path),
            )
            ..orderBy([(o) => OrderingTerm.asc(o.seq)]))
          .get();

  Future<void> removeOp(String opId) =>
      (delete(outbox)..where((o) => o.opId.equals(opId))).go();

  Future<void> rejectOp(String opId, String error) =>
      (update(outbox)..where((o) => o.opId.equals(opId))).write(
        OutboxCompanion(status: const Value('rad_etildi'), error: Value(error)),
      );

  Future<void> requeueOp(String opId) =>
      (update(outbox)..where((o) => o.opId.equals(opId))).write(
        const OutboxCompanion(status: Value('kutmoqda'), error: Value(null)),
      );

  /// Boshqa foydalanuvchi kirganda hammasini tozalash.
  Future<void> wipe() => transaction(() async {
    await delete(syncRows).go();
    await delete(outbox).go();
    await delete(meta).go();
  });
}
