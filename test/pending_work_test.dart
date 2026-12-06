import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/data/local/database.dart';
import 'package:miniboss/features/ish_yozish/data/work_repository.dart';
import 'package:miniboss/features/ish_yozish/domain/work_models.dart';

OutboxData _op(
  int seq,
  Map<String, Object?> body, {
  String status = 'kutmoqda',
  String path = '/ish-yozuvlari',
}) => OutboxData(
  seq: seq,
  opId: 'op$seq',
  method: 'POST',
  path: path,
  body: jsonEncode(body),
  status: status,
  createdAt: 1000 * seq,
);

Map<String, Object?> _body(String uuid, int worker, int qty, {int dept = 3}) =>
    {
      'uuid': uuid,
      'ishchi_id': worker,
      'bolim_id': dept,
      'model_id': 1,
      'tur_id': 2,
      'soni': qty,
    };

void main() {
  final today = DateTime(2026, 12, 5);

  test(
    'faqat kutayotgan POST /ish-yozuvlari olinadi, serverdagisi takrorlanmaydi',
    () {
      final list = pendingWorkEntries(
        [
          _op(1, _body('a', 31, 10)),
          _op(2, _body('b', 31, 5), status: 'rad_etildi'),
          _op(3, _body('c', 31, 7), path: '/sotuvlar'),
          _op(4, _body('d', 32, 4)),
        ],
        today: today,
        serverUuids: {'d'},
        writerId: 7,
      );
      expect(list, hasLength(1));
      final e = list.single;
      expect(
        (e.id, e.pending, e.quantity, e.typeId, e.date, e.writerId),
        (-1, true, 10, 2, today, 7),
      );
    },
  );

  test('navbatdagilar ro‘yxat tepasida, eng yangisi birinchi', () {
    final pending = pendingWorkEntries([
      _op(1, _body('a', 31, 10)),
      _op(2, _body('b', 31, 5)),
    ], today: today);
    final server = [
      WorkEntry(
        id: 5,
        date: today,
        workerId: 31,
        departmentId: 3,
        modelId: 1,
        typeId: 2,
        quantity: 3,
      ),
    ];
    expect(mergePendingEntries(server, pending).map((e) => e.id), [-2, -1, 5]);
  });

  test('bo‘limning bugungi hisobiga navbatdagilar qo‘shiladi', () {
    const day = DepartmentDay(
      department: Department(3, 'Тикув'),
      total: 20,
      workers: [
        WorkerDay(
          worker: Worker(id: 31, fio: 'A', departmentId: 3),
          quantity: 20,
        ),
      ],
    );
    final pending = pendingWorkEntries([
      _op(1, _body('a', 31, 10)),
      _op(2, _body('b', 32, 4)),
      _op(3, _body('c', 33, 6, dept: 1)),
    ], today: today);
    final merged = departmentDayWithPending(day, pending, names: {32: 'B'});
    expect(merged.total, 34);
    expect(
      [
        for (final w in merged.workers)
          (w.worker.id, w.quantity, w.last?.pending),
      ],
      [(31, 30, true), (32, 4, true)],
    );
  });
}
