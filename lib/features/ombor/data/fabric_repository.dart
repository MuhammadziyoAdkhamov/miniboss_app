import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/sync/offline_writer.dart';
import '../../../core/utils/format.dart';
import '../../../data/local/database_provider.dart';
import '../../../data/demo/demo_deps.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/fabric_models.dart';

abstract class FabricRepository {
  Future<List<Fabric>> fabrics();
  Future<void> submit(
    FabricAction action,
    int fabricId,
    Decimal quantity, {
    int? branchId,
    Decimal? price,
    int? orderId,
    String? note,
    Decimal? usdPrice,
    Decimal? rate,
  });

  /// Qoldiqni haqiqiy sanoq bo'yicha tuzatadi (farqni server yozadi).
  Future<void> correct(
    int fabricId,
    Decimal actual,
    String note, {
    int? branchId,
  });

  /// Yangi mato (nomi + ixtiyoriy rang); yaratilgan id qaytadi.
  Future<int?> addFabric(String name, {int? colorId, int? branchId});

  /// Mato nomini o'zgartiradi (filial belgisi saqlanadi).
  Future<void> renameFabric(Fabric fabric, String name);

  Future<void> deleteFabric(int id);
}

class DemoFabricRepository implements FabricRepository {
  DemoFabricRepository(this._d);
  final DemoDeps _d;

  @override
  Future<List<Fabric>> fabrics() async => _d.store.fabrics;

  @override
  Future<void> submit(
    FabricAction action,
    int fabricId,
    Decimal quantity, {
    int? branchId,
    Decimal? price,
    int? orderId,
    String? note,
    Decimal? usdPrice,
    Decimal? rate,
  }) async {
    final f = _d.store.fabrics.firstWhere((e) => e.id == fabricId);
    final incoming = action.incoming;
    if (!incoming && quantity > f.stock) {
      throw ApiException(
        status: 400,
        detail:
            'Омборда етарли эмас: бор ${f.stock} ${f.unit}, сўралди $quantity',
      );
    }
    _d.store.fabrics = [
      for (final e in _d.store.fabrics)
        if (e.id == fabricId)
          Fabric(
            id: e.id,
            name: e.name,
            unit: e.unit,
            stock: incoming ? e.stock + quantity : e.stock - quantity,
            colorId: e.colorId,
            branchId: e.branchId,
          )
        else
          e,
    ];
    _d.notify();
  }

  @override
  Future<void> correct(
    int fabricId,
    Decimal actual,
    String note, {
    int? branchId,
  }) async {
    _d.store.fabrics = [
      for (final e in _d.store.fabrics)
        if (e.id == fabricId)
          Fabric(
            id: e.id,
            name: e.name,
            unit: e.unit,
            stock: actual,
            colorId: e.colorId,
            branchId: e.branchId,
          )
        else
          e,
    ];
    _d.notify();
  }

  @override
  Future<int?> addFabric(String name, {int? colorId, int? branchId}) async {
    final id = _d.store.nextId();
    _d.store.fabrics = [
      ..._d.store.fabrics,
      Fabric(
        id: id,
        colorId: colorId,
        name: name.trim(),
        unit: 'kg',
        stock: Decimal.zero,
        branchId: branchId,
      ),
    ];
    _d.notify();
    return id;
  }

  @override
  Future<void> renameFabric(Fabric fabric, String name) async {
    _d.store.fabrics = [
      for (final e in _d.store.fabrics)
        if (e.id == fabric.id)
          Fabric(
            id: e.id,
            name: name.trim(),
            unit: e.unit,
            stock: e.stock,
            colorId: e.colorId,
            branchId: e.branchId,
          )
        else
          e,
    ];
    _d.notify();
  }

  @override
  Future<void> deleteFabric(int id) async {
    _d.store.fabrics = [
      for (final e in _d.store.fabrics)
        if (e.id != id) e,
    ];
    _d.notify();
  }
}

/// Server: /ombor/mato-qoldigi, /ombor/mato-kirim, /ombor/qaytdi, /ombor/bichuvga, /ombor/brak, /matolar.
class ApiFabricRepository implements FabricRepository {
  ApiFabricRepository(this._ref);
  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  @override
  Future<List<Fabric>> fabrics() => apiCall(() async {
    // Navbatdagi (yuborilmagan) harakatlar qoldiqqa qo'shiladi/ayriladi:
    // internetsiz ham ortiqcha chiqim qilinmasin.
    final db = _ref.read(databaseProvider);
    final pending = <int, Decimal>{};
    for (final (path, sign) in [
      ('/ombor/mato-kirim', 1),
      ('/ombor/qaytdi', 1),
      ('/ombor/bichuvga', -1),
      ('/ombor/brak', -1),
    ]) {
      for (final op in await db.pendingOpsFor('POST', path)) {
        if (op.body == null) continue;
        final b = jsonDecode(op.body!) as Map<String, dynamic>;
        final id = asInt(b['mato_id']);
        final q = Decimal.tryParse(b['miqdor']?.toString() ?? '');
        if (id == null || q == null) continue;
        pending[id] = (pending[id] ?? Decimal.zero) + (sign > 0 ? q : -q);
      }
    }
    // Navbatdagi bichuv yozuvi: mato chiqimini server yozuv bilan birga qiladi.
    for (final op in await db.pendingOpsFor('POST', '/ish-yozuvlari')) {
      if (op.body == null) continue;
      final b = jsonDecode(op.body!) as Map<String, dynamic>;
      final id = asInt(b['mato_id']);
      final q = Decimal.tryParse(b['mato_kg']?.toString() ?? '');
      if (id == null || q == null) continue;
      pending[id] = (pending[id] ?? Decimal.zero) - q;
    }
    return [
      for (final j in asRows(
        (await _dio.get(
          '/ombor/mato-qoldigi',
          queryParameters: {'faqat_bori': false},
        )).data,
      ))
        if (splitBranchTag(j['nomi']?.toString() ?? '') case (
          final name,
          final branch,
        ))
          Fabric(
            id: asInt(j['mato_id']) ?? 0,
            name: name,
            unit: j['olchov']?.toString() ?? 'kg',
            stock:
                dec(j['qoldiq']) +
                (pending[asInt(j['mato_id'])] ?? Decimal.zero),
            colorId: asInt(j['rang_id']),
            branchId: asInt(j['filial_id']) ?? branch,
            received: j['kirim'] == null ? null : dec(j['kirim']),
            toCutting: j['bichuvga'] == null ? null : dec(j['bichuvga']),
            returned: j['qaytdi'] == null ? null : dec(j['qaytdi']),
            defect: j['brak'] == null ? null : dec(j['brak']),
          ),
    ];
  });

  @override
  Future<void> submit(
    FabricAction action,
    int fabricId,
    Decimal quantity, {
    int? branchId,
    Decimal? price,
    int? orderId,
    String? note,
    Decimal? usdPrice,
    Decimal? rate,
  }) => apiCall(() async {
    final auth = _ref.read(authProvider);
    final requiresSelection = auth is AuthLoggedIn && auth.user.picksBranch;
    final effectiveBranch = requiresSelection
        ? branchId
        : auth is AuthLoggedIn
        ? auth.user.branch
        : branchId;
    if (effectiveBranch == null || effectiveBranch <= 0) {
      throw const ApiException(
        status: 400,
        detail: 'Filial tanlanmagan (filial_id)',
      );
    }
    final path = switch (action) {
      FabricAction.receive => '/ombor/mato-kirim',
      FabricAction.returned => '/ombor/qaytdi',
      FabricAction.toCutting => '/ombor/bichuvga',
      FabricAction.defect => '/ombor/brak',
    };
    // Navbat orqali: javob kelmay qolsa (sekin internet) ham bir uuid bilan
    // qayta yuboriladi — mato ikki marta yozilmaydi; internetsiz navbatga tushadi.
    final r = await _ref.read(offlineWriterProvider).send('POST', path, {
      'uuid': const Uuid().v4(),
      'filial_id': effectiveBranch,
      'mato_id': fabricId,
      'miqdor': quantity.toString(),
      if (action == FabricAction.receive && price != null)
        'narx': price.toString(),
      // Dollarda: server narx = narx_asl × kurs (so'm) qiladi va ikkalasini saqlaydi.
      if (action == FabricAction.receive &&
          usdPrice != null &&
          rate != null) ...{
        'valyuta': 'USD',
        'narx_asl': usdPrice.toString(),
        'kurs': rate.toString(),
      },
      'buyurtma_id': ?orderId,
      if (note != null && note.trim().isNotEmpty) 'izoh': note.trim(),
    });
    _ref.invalidate(fabricsProvider);
    if (r is Queued) throw const QueuedWrite();
  });

  @override
  Future<void> correct(
    int fabricId,
    Decimal actual,
    String note, {
    int? branchId,
  }) => apiCall(() async {
    final auth = _ref.read(authProvider);
    final requiresSelection = auth is AuthLoggedIn && auth.user.picksBranch;
    final effectiveBranch = requiresSelection
        ? branchId
        : auth is AuthLoggedIn
        ? auth.user.branch
        : branchId;
    if (effectiveBranch == null || effectiveBranch <= 0) {
      throw const ApiException(
        status: 400,
        detail: 'Filial tanlanmagan (filial_id)',
      );
    }
    await _dio.post(
      '/ombor/tuzatish',
      data: {
        'filial_id': effectiveBranch,
        'mato_id': fabricId,
        'haqiqiy_qoldiq': actual.toString(),
        'izoh': note.trim(),
      },
    );
    _ref.invalidate(fabricsProvider);
  });

  @override
  Future<int?> addFabric(String name, {int? colorId, int? branchId}) =>
      apiCall(() async {
        // Mato filialga tegishli (server `filial_id`; filialli xodimda
        // server o'zi qo'yadi).
        final auth = _ref.read(authProvider);
        final branch = auth is AuthLoggedIn && !auth.user.picksBranch
            ? auth.user.branch
            : branchId;
        final key = name.trim().toLowerCase();
        final existing = await _ref.read(fabricsProvider.future);
        if (existing.any(
          (f) => f.branchId == branch && f.name.trim().toLowerCase() == key,
        )) {
          throw ApiException(status: 409, detail: 'Бу ном бор: ${name.trim()}');
        }
        final r = await _dio.post(
          '/matolar',
          data: {
            'nomi': name.trim(),
            'olchov': 'kg',
            'rang_id': ?colorId,
            'filial_id': ?branch,
          },
        );
        _ref.invalidate(fabricsProvider);
        final data = r.data;
        return data is Map ? (data['id'] as num?)?.toInt() : null;
      });

  @override
  Future<void> renameFabric(Fabric fabric, String name) => apiCall(() async {
    await _dio.put('/matolar/${fabric.id}', data: {'nomi': name.trim()});
    _ref.invalidate(fabricsProvider);
  });

  @override
  Future<void> deleteFabric(int id) => apiCall(() async {
    await _dio.delete('/matolar/$id');
    _ref.invalidate(fabricsProvider);
  });
}

final fabricRepositoryProvider = Provider<FabricRepository>(
  (ref) => ref.watch(apiModeProvider)
      ? ApiFabricRepository(ref)
      : DemoFabricRepository(demoDeps(ref)),
);

/// Filialli foydalanuvchi faqat o'z filiali matosini (va umumiy eski
/// matoni) ko'radi; bos/admin — hammasini.
final fabricsProvider = FutureProvider<List<Fabric>>((ref) async {
  final all = await ref.watch(fabricRepositoryProvider).fabrics();
  final auth = ref.watch(authProvider);
  final branch = auth is AuthLoggedIn ? auth.user.branch : null;
  // Bos/admin (va filialsiz omborchi) hammasini ko'radi; filialli
  // foydalanuvchi faqat o'z matosi va umumiy (belgisiz) matoni ko'radi.
  if (auth is! AuthLoggedIn || auth.user.picksBranch) return all;
  if (branch == null) return all.where((f) => f.branchId == null).toList();
  return [
    for (final f in all)
      if (f.branchId == null || f.branchId == branch) f,
  ];
});
