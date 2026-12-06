import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/local/database_provider.dart';
import '../network/api_exception.dart';
import '../network/dio_provider.dart';
import 'sync_tables.dart';

class SyncService {
  SyncService(this._ref);
  final Ref _ref;

  bool _busy = false;

  Future<void> syncAll() async {
    if (_busy) return;
    _busy = true;
    try {
      await push();
      await pull();
    } finally {
      _busy = false;
    }
  }

  Future<void> push() async {
    final db = _ref.read(databaseProvider);
    final dio = _ref.read(dioProvider);
    final ops = await db.pendingOutbox();
    if (ops.isEmpty) return;
    try {
      final r = await dio.post(
        '/sync/push',
        data: {
          'amallar': [
            for (final op in ops)
              {
                'id': op.opId,
                'usul': op.method,
                'yol': op.path,
                'malumot': op.body == null ? null : jsonDecode(op.body!),
              },
          ],
        },
      );
      final natijalar = (r.data['natijalar'] as List?) ?? const [];
      for (final n in natijalar) {
        final m = n as Map<String, dynamic>;
        final opId = m['id'] as String;
        switch (m['holat']) {
          case 'ok':
            await db.removeOp(opId);
          case 'rad_etildi':
            await db.rejectOp(opId, m['javob']?['detail']?.toString() ?? '');
        }
      }
    } on DioException {
      return;
    }
  }

  Future<void> pull() async {
    final db = _ref.read(databaseProvider);
    final dio = _ref.read(dioProvider);
    var kursor = await db.getMeta('kursor');
    while (true) {
      final Response r;
      try {
        r = await dio.get('/sync/pull', queryParameters: {'kursor': ?kursor});
      } on DioException {
        return;
      }
      final data = r.data as Map<String, dynamic>;
      final jadvallar =
          (data['jadvallar'] as Map?)?.cast<String, dynamic>() ?? const {};
      final ochirilganlar =
          (data['ochirilganlar'] as Map?)?.cast<String, dynamic>() ?? const {};
      final keyingiKursor = data['keyingi_kursor'] as String?;
      final yanaBor = data['yana_bor'] == true;
      if (kDebugMode) {
        for (final jadval in jadvallar.keys) {
          debugPrint('sync/pull jadval: $jadval');
        }
      }
      await db.transaction(() async {
        for (final e in jadvallar.entries) {
          final rows = e.value as List;
          await db.upsertRows(
            e.key,
            rows.map(
              (row) =>
                  ((row as Map<String, dynamic>)['id'] as int, jsonEncode(row)),
            ),
          );
        }
        for (final e in ochirilganlar.entries) {
          final ids = (e.value as List).cast<int>();
          if (ids.isNotEmpty) await db.deleteRows(e.key, ids);
        }
        if (keyingiKursor != null) await db.setMeta('kursor', keyingiKursor);
      });
      if (!yanaBor) break;
      kursor = keyingiKursor;
    }
  }

  Future<void> loadReference() async {
    final dio = _ref.read(dioProvider);
    final db = _ref.read(databaseProvider);
    try {
      final r = await apiCall(() => dio.get('/malumotnomalar'));
      final data = r.data as Map<String, dynamic>;
      const keys = {
        'modellar': SyncTable.models,
        'mahsulot_turlari': SyncTable.productTypes,
        'ranglar': SyncTable.colors,
        'razmerlar': SyncTable.sizes,
      };
      for (final e in keys.entries) {
        final rows = (data[e.key] as List?) ?? const [];
        await db.upsertRows(
          e.value,
          rows.map(
            (row) =>
                ((row as Map<String, dynamic>)['id'] as int, jsonEncode(row)),
          ),
        );
      }
    } on ApiException {
      return;
    }
  }
}
