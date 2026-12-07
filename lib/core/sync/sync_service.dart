import 'dart:convert';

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

  /// Band paytida yana so'ralsa (masalan, yangi amal navbatga tushdi),
  /// joriy sinxron tugagach yana bir marta aylanadi.
  bool _again = false;

  Future<void> syncAll() async {
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    try {
      do {
        _again = false;
        await push();
        await pull();
      } while (_again);
    } finally {
      _busy = false;
    }
  }

  /// Navbatni yuboradi. Hech qachon xato tashlamaydi: davriy taymer va
  /// ulanish tinglovchilari uni kutmasdan chaqiradi.
  Future<void> push() async {
    try {
      final db = _ref.read(databaseProvider);
      final ops = await db.pendingOutbox();
      if (ops.isEmpty) return;
      final methods = {for (final op in ops) op.opId: op.method.toUpperCase()};
      final r = await _ref
          .read(dioProvider)
          .post(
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
      final data = r.data;
      final natijalar = data is Map ? data['natijalar'] : null;
      if (natijalar is! List) return;
      for (final n in natijalar) {
        if (n is! Map) continue;
        final opId = n['id'];
        if (opId is! String) continue;
        // Qayta yuborilgan o'chirish: yozuv allaqachon yo'q — maqsadga
        // erishilgan, navbatdan olib tashlanadi.
        if (methods[opId] == 'DELETE' && _asInt(n['status_code']) == 404) {
          await db.removeOp(opId);
          continue;
        }
        switch (n['holat']) {
          case 'ok':
            await db.removeOp(opId);
          case 'rad_etildi':
            final javob = n['javob'];
            await db.rejectOp(
              opId,
              (javob is Map ? javob['detail'] : null)?.toString() ?? '',
            );
        }
      }
    } on Object catch (e) {
      if (kDebugMode) debugPrint('sync/push: $e');
    }
  }

  /// Serverdagi o'zgarishlarni oladi. Hech qachon xato tashlamaydi.
  Future<void> pull() async {
    try {
      final db = _ref.read(databaseProvider);
      final dio = _ref.read(dioProvider);
      var kursor = await db.getMeta('kursor');
      while (true) {
        final r = await dio.get(
          '/sync/pull',
          queryParameters: {'kursor': ?kursor},
        );
        final data = r.data;
        if (data is! Map) return;
        final jadvallar = data['jadvallar'] is Map
            ? (data['jadvallar'] as Map).cast<String, dynamic>()
            : const <String, dynamic>{};
        final ochirilganlar = data['ochirilganlar'] is Map
            ? (data['ochirilganlar'] as Map).cast<String, dynamic>()
            : const <String, dynamic>{};
        final kk = data['keyingi_kursor'];
        final keyingiKursor = kk is String ? kk : null;
        final yanaBor = data['yana_bor'] == true;
        if (kDebugMode) {
          for (final jadval in jadvallar.keys) {
            debugPrint('sync/pull jadval: $jadval');
          }
        }
        await db.transaction(() async {
          for (final e in jadvallar.entries) {
            final rows = e.value is List ? e.value as List : const [];
            await db.upsertRows(e.key, [
              for (final row in rows)
                if (row is Map && _asInt(row['id']) != null)
                  (_asInt(row['id'])!, jsonEncode(row)),
            ]);
          }
          for (final e in ochirilganlar.entries) {
            final ids = [
              if (e.value is List)
                for (final id in e.value as List)
                  if (_asInt(id) != null) _asInt(id)!,
            ];
            if (ids.isNotEmpty) await db.deleteRows(e.key, ids);
          }
          if (keyingiKursor != null) await db.setMeta('kursor', keyingiKursor);
        });
        // Kursor kelmasa davom etib bo'lmaydi: aks holda bir sahifa
        // cheksiz qayta so'raladi.
        if (!yanaBor || keyingiKursor == null) break;
        kursor = keyingiKursor;
      }
    } on Object catch (e) {
      if (kDebugMode) debugPrint('sync/pull: $e');
    }
  }

  static int? _asInt(Object? v) => switch (v) {
    final int i => i,
    final String s => int.tryParse(s),
    _ => null,
  };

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
        await db.upsertRows(e.value, [
          for (final row in rows)
            if (row is Map && _asInt(row['id']) != null)
              (_asInt(row['id'])!, jsonEncode(row)),
        ]);
      }
    } on Object catch (e) {
      if (kDebugMode) debugPrint('malumotnomalar: $e');
      return;
    }
  }
}
