import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/demo/demo_deps.dart';
import '../models/catalog.dart';
import '../network/api_exception.dart';
import '../network/api_mode.dart';
import '../network/dio_provider.dart';
import '../utils/format.dart';

abstract class CatalogRepository {
  Future<Catalog> catalog();
  Future<int> saveModel(CatalogItem item);
  Future<void> deleteModel(int id);
  Future<void> saveColor(CatalogItem item);
  Future<void> deleteColor(int id);

  /// Yangi qism (mahsulot turi), id qaytaradi. Ishbay narx shu qismga qo'yiladi.
  Future<int> addType(String name);
  Future<void> renameType(int id, String name);
  Future<void> deleteType(int id);

  /// Model rasmi (bichuv markeri). Eski rasm almashtiriladi.
  Future<void> setModelPhoto(int modelId, String filePath);
}

class DemoCatalogRepository implements CatalogRepository {
  DemoCatalogRepository(this._d);
  final DemoDeps _d;

  @override
  Future<Catalog> catalog() async => _d.store.catalog;

  @override
  Future<int> saveModel(CatalogItem item) async {
    final old = _d.store.catalog.models.where((m) => m.id == item.id);
    final saved = item.id == 0
        ? CatalogItem(_d.store.nextId(), item.name, rate: item.rate)
        : CatalogItem(
            item.id,
            item.name,
            rate: item.rate,
            photo: item.photo ?? old.firstOrNull?.photo,
          );
    final i = _d.store.catalog.models.indexWhere((m) => m.id == saved.id);
    if (i < 0) {
      _d.store.catalog.models.add(saved);
    } else {
      _d.store.catalog.models[i] = saved;
    }
    _d.notify();
    return saved.id;
  }

  @override
  Future<void> deleteModel(int id) async {
    if (_d.store.modelInUse(id)) {
      throw const ApiException(
        status: 400,
        detail: 'Бу модел ишлатилган — ўчириб бўлмайди',
      );
    }
    _d.store.catalog.models.removeWhere((m) => m.id == id);
    _d.notify();
  }

  @override
  Future<void> saveColor(CatalogItem item) async {
    final list = _d.store.catalog.colors;
    final i = list.indexWhere((c) => c.id == item.id);
    if (item.id == 0 || i < 0) {
      list.add(CatalogItem(_d.store.nextId(), item.name, color: item.color));
    } else {
      list[i] = item;
    }
    _d.notify();
  }

  @override
  Future<void> deleteColor(int id) async {
    _d.store.catalog.colors.removeWhere((c) => c.id == id);
    _d.notify();
  }

  @override
  Future<int> addType(String name) async {
    final types = _d.store.catalog.types;
    final same = types.where(
      (t) => t.name.trim().toLowerCase() == name.trim().toLowerCase(),
    );
    if (same.isNotEmpty) return same.first.id;
    final id = _d.store.nextId();
    types.add(CatalogItem(id, name.trim()));
    _d.notify();
    return id;
  }

  @override
  Future<void> renameType(int id, String name) async {
    final types = _d.store.catalog.types;
    final i = types.indexWhere((t) => t.id == id);
    if (i >= 0) types[i] = CatalogItem(id, name.trim());
    _d.notify();
  }

  @override
  Future<void> deleteType(int id) async {
    _d.store.catalog.types.removeWhere((t) => t.id == id);
    _d.notify();
  }

  @override
  Future<void> setModelPhoto(int modelId, String filePath) async {
    final models = _d.store.catalog.models;
    final i = models.indexWhere((m) => m.id == modelId);
    if (i < 0) throw const ApiException(status: 404);
    final m = models[i];
    models[i] = CatalogItem(m.id, m.name, rate: m.rate, photo: filePath);
    _d.notify();
  }
}

class ApiCatalogRepository implements CatalogRepository {
  ApiCatalogRepository(this._ref);
  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  static Color? _hex(Object? v) {
    final s = v?.toString().replaceFirst('#', '') ?? '';
    final n = int.tryParse(s, radix: 16);
    return s.length == 6 && n != null ? Color(0xFF000000 | n) : null;
  }

  static String _toHex(Color c) =>
      '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

  static List<CatalogItem> _items(Object? rows, {bool color = false}) => [
    for (final j in asRows(rows))
      if (j['faol'] != false)
        CatalogItem(
          asInt(j['id']) ?? 0,
          j['nomi']?.toString() ?? '',
          color: color ? _hex(j['hex_kod']) : null,
          rate: j['narx'] == null ? null : dec(j['narx']),
          photo: (j['rasm_kichik_url'] ?? j['rasm_url'])?.toString(),
          photoFull: j['rasm_url']?.toString(),
          branchId: asInt(j['filial_id']),
        ),
  ];

  @override
  Future<Catalog> catalog() => apiCall(() async {
    final d = (await _dio.get('/malumotnomalar')).data as Map<String, dynamic>;
    final sizes = asRows(d['razmerlar'])
      ..sort(
        (a, b) => (asInt(a['tartib']) ?? 0).compareTo(asInt(b['tartib']) ?? 0),
      );
    return Catalog(
      models: _items(d['modellar']),
      types: _items(d['mahsulot_turlari']),
      colors: _items(d['ranglar'], color: true),
      sizes: _items(sizes),
    );
  });

  /// Bir xil nom (katta-kichik harf va bo'shliqlarsiz) ikkinchi marta
  /// yaratilmasin: hisob ikki id'ga bo'linib ketadi.
  Future<void> _unique(
    List<CatalogItem> Function(Catalog c) list,
    String name,
    int selfId,
  ) async {
    final key = name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
    final c = await _ref.read(catalogProvider.future);
    final clash = list(c).any(
      (i) =>
          i.id != selfId &&
          i.name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ') == key,
    );
    if (clash) {
      throw ApiException(status: 409, detail: 'Бу ном бор: ${name.trim()}');
    }
  }

  Future<void> _write(Future<Object?> Function() f) async {
    await apiCall(f);
    _ref.invalidate(catalogProvider);
  }

  @override
  Future<int> saveModel(CatalogItem item) async {
    await _unique((c) => c.models, item.name, item.id);
    final r = await apiCall(
      () => item.id == 0
          ? _dio.post(
              '/modellar',
              data: {'nomi': item.name, 'filial_id': ?item.branchId},
            )
          : _dio.put(
              '/modellar/${item.id}',
              data: {'nomi': item.name, 'filial_id': ?item.branchId},
            ),
    );
    _ref.invalidate(catalogProvider);
    return asInt((r.data as Map?)?['id']) ?? item.id;
  }

  @override
  Future<void> deleteModel(int id) =>
      _write(() => _dio.delete('/modellar/$id'));

  @override
  Future<void> saveColor(CatalogItem item) async {
    await _unique((c) => c.colors, item.name, item.id);
    final body = {
      'nomi': item.name,
      if (item.color != null) 'hex_kod': _toHex(item.color!),
    };
    return _write(
      () => item.id == 0
          ? _dio.post('/ranglar', data: body)
          : _dio.put('/ranglar/${item.id}', data: body),
    );
  }

  @override
  Future<void> deleteColor(int id) => _write(() => _dio.delete('/ranglar/$id'));

  @override
  Future<int> addType(String name) async {
    await _unique((c) => c.types, name, 0);
    final r = await apiCall(
      () => _dio.post('/mahsulot-turlari', data: {'nomi': name.trim()}),
    );
    _ref.invalidate(catalogProvider);
    return asInt((r.data as Map)['id']) ?? 0;
  }

  @override
  Future<void> renameType(int id, String name) async {
    await _unique((c) => c.types, name, id);
    return _write(
      () => _dio.put('/mahsulot-turlari/$id', data: {'nomi': name.trim()}),
    );
  }

  @override
  Future<void> deleteType(int id) =>
      _write(() => _dio.delete('/mahsulot-turlari/$id'));

  @override
  Future<void> setModelPhoto(int modelId, String filePath) => _write(() async {
    // Baytlar XFile orqali: telefonda ham, web'da (blob) ham ishlaydi.
    final file = XFile(filePath);
    final type = _imageSubtype(file);
    return _dio.put(
      '/modellar/$modelId/rasm',
      data: FormData.fromMap({
        'fayl': MultipartFile.fromBytes(
          await file.readAsBytes(),
          filename: 'rasm.${type == 'jpeg' ? 'jpg' : type}',
          contentType: DioMediaType('image', type),
        ),
      }),
    );
  });
}

/// Rasm turi (jpeg/png/webp). Web'da yo'l blob URL bo'ladi — unda kengaytma
/// fayl nomidan yoki MIME turidan olinadi; topilmasa jpeg.
String _imageSubtype(XFile file) {
  String? ext(String s) {
    final i = s.lastIndexOf('.');
    if (i < 0) return null;
    final e = s.substring(i + 1).toLowerCase();
    return RegExp(r'^[a-z0-9]{1,4}$').hasMatch(e) ? e : null;
  }

  final e =
      ext(file.path) ??
      ext(file.name) ??
      file.mimeType?.split('/').last.toLowerCase();
  return switch (e) {
    'png' => 'png',
    'webp' => 'webp',
    _ => 'jpeg',
  };
}

final catalogRepositoryProvider = Provider<CatalogRepository>(
  (ref) => ref.watch(apiModeProvider)
      ? ApiCatalogRepository(ref)
      : DemoCatalogRepository(demoDeps(ref)),
);

final catalogProvider = FutureProvider<Catalog>(
  (ref) => ref.watch(catalogRepositoryProvider).catalog(),
);
