import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../data/local/database_provider.dart';
import '../network/api_exception.dart';
import '../network/dio_provider.dart';
import 'sync_controller.dart';

sealed class WriteResult {
  const WriteResult();
}

class Sent extends WriteResult {
  const Sent(this.data);
  final Object? data;
}

class Queued extends WriteResult {
  const Queued();
}

/// Internet yo'q: amal telefonda navbatga qo'yildi, keyin o'zi yuboriladi.
/// UI buni xato emas, "navbatga qo'shildi" deb ko'rsatadi.
class QueuedWrite implements Exception {
  const QueuedWrite();
}

class OfflineWriter {
  OfflineWriter(this._ref);
  final Ref _ref;

  Future<WriteResult> send(
    String method,
    String path,
    Map<String, dynamic>? body,
  ) async {
    final db = _ref.read(databaseProvider);
    // Navbatda eski amallar bo'lsa, yangisi ham navbat oxiriga qo'yiladi:
    // aks holda keyinroq yuborilgan eski PUT yangi tahrirni ustidan yozadi.
    if ((await db.pendingOutbox()).isNotEmpty) {
      await _enqueue(method, path, body);
      unawaited(_ref.read(syncProvider.notifier).requestSync());
      return const Queued();
    }
    try {
      final r = await apiCall(
        () => _ref
            .read(dioProvider)
            .request(
              path,
              data: body,
              options: Options(method: method),
            ),
      );
      unawaited(_ref.read(syncProvider.notifier).requestSync());
      return Sent(r.data);
    } on ApiException catch (e) {
      if (!e.isNetwork) rethrow;
      await _enqueue(method, path, body);
      return const Queued();
    }
  }

  Future<void> _enqueue(
    String method,
    String path,
    Map<String, dynamic>? body,
  ) => _ref
      .read(databaseProvider)
      .enqueue(
        const Uuid().v4(),
        method,
        path,
        body == null ? null : jsonEncode(body),
      );
}

final offlineWriterProvider = Provider((ref) => OfflineWriter(ref));
