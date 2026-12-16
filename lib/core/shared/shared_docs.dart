/// Hamma telefonda umumiy ma'lumotnomalar (`/shared/{scope}`): xarajat
/// kategoriyalari, bo'limlar, ranglar, qism narxlari, bichuv qismlari,
/// ombordagi ranglar.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api/api_error.dart';
import '../api/dio_client.dart';

/// Bitta hujjat manzili.
typedef DocRef = ({String scope, int? entityId, int? filialId});

DocRef docRef(String scope, {int? entityId, int? filialId}) =>
    (scope: scope, entityId: entityId, filialId: filialId);

class SharedDocs {
  SharedDocs(this._api, [FlutterSecureStorage? storage])
    : _storage = storage ?? const FlutterSecureStorage();

  final ApiClient _api;
  final FlutterSecureStorage _storage;

  /// O'qilgan versiya: yozishda yuboriladi, birovning o'zgarishi bosib
  /// ketmasin.
  final Map<DocRef, int> _versions = {};

  static String _path(DocRef d) {
    final q = [
      if (d.entityId != null) 'entity_id=${d.entityId}',
      if (d.filialId != null) 'filial_id=${d.filialId}',
    ].join('&');
    return '/shared/${d.scope}${q.isEmpty ? '' : '?$q'}';
  }

  static String _cacheKey(DocRef d) =>
      'shared_${d.scope}_${d.entityId ?? 0}_${d.filialId ?? 0}';

  /// Serverdagi qiymat; hali yozilmagan bo'lsa `null`. Internet yo'q bo'lsa
  /// telefondagi oxirgi nusxa.
  ///
  /// [legacy] — server qo'shilguncha telefonda saqlangan qiymat: serverda
  /// hali yo'q bo'lsa u ko'rsatiladi va serverga ko'chiriladi.
  Future<Object?> load(
    DocRef doc, {
    Future<Object?> Function()? legacy,
  }) async {
    final Map<String, dynamic> json;
    try {
      json = await _api.get<Map<String, dynamic>>(_path(doc));
    } on ApiFailure catch (e) {
      if (!e.isNetwork) rethrow;
      final cached = await _readLocal(_cacheKey(doc));
      if (cached == null) rethrow;
      return cached;
    }
    final version = (json['version'] as num).toInt();
    _versions[doc] = version;
    if (version > 0) {
      await _cache(doc, json['value']);
      return json['value'];
    }
    final old = await legacy?.call();
    if (old == null) return null;
    try {
      await save(doc, old);
    } on Object catch (e) {
      // Bu rolga yozish yopiq bo'lishi mumkin: telefondagisi ko'rinaveradi.
      debugPrint("${doc.scope} serverga ko'chmadi: $e");
    }
    return old;
  }

  /// To'liq almashtiradi. Boshqa odam o'zgartirgan bo'lsa server 409 beradi.
  Future<void> save(DocRef doc, Object value) async {
    final json = await _api.put<Map<String, dynamic>>(
      _path(doc),
      data: {'value': value, 'version': _versions[doc] ?? 0},
    );
    _versions[doc] = (json['version'] as num).toInt();
    await _cache(doc, value);
  }

  Future<void> _cache(DocRef doc, Object? value) async {
    try {
      await _storage.write(key: _cacheKey(doc), value: jsonEncode(value));
    } on Object catch (e) {
      debugPrint('Nusxa saqlanmadi: $e');
    }
  }

  Future<Object?> _readLocal(String key) async {
    try {
      final raw = await _storage.read(key: key);
      return raw == null || raw.isEmpty ? null : jsonDecode(raw);
    } on Object catch (e) {
      debugPrint("Telefondagi yozuv o'qilmadi ($key): $e");
      return null;
    }
  }

  /// Eski kalitdagi (faqat telefonda turgan) qiymatni o'qiydi.
  Future<Object?> Function() legacyKey(String key) =>
      () => _readLocal(key);
}

final sharedDocsProvider = Provider<SharedDocs>(
  (ref) => SharedDocs(ref.watch(apiClientProvider)),
);
