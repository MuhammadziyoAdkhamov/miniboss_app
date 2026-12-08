import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/sync/offline_writer.dart';
import '../../../core/utils/format.dart';
import '../../../data/demo/demo_deps.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/domain/user.dart';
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
  }) async {
    final f = _d.store.fabrics.firstWhere((e) => e.id == fabricId);
    final incoming = action == FabricAction.receive;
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
}

/// Server: /ombor/mato-qoldigi, /ombor/mato-kirim, /ombor/bichuvga, /ombor/brak, /matolar.
class ApiFabricRepository implements FabricRepository {
  ApiFabricRepository(this._ref);
  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  @override
  Future<List<Fabric>> fabrics() => apiCall(
    () async => [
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
            stock: dec(j['qoldiq']),
            colorId: asInt(j['rang_id']),
            branchId: branch,
          ),
    ],
  );

  @override
  Future<void> submit(
    FabricAction action,
    int fabricId,
    Decimal quantity, {
    int? branchId,
    Decimal? price,
    int? orderId,
    String? note,
  }) => apiCall(() async {
    final auth = _ref.read(authProvider);
    final requiresSelection =
        auth is AuthLoggedIn &&
        (auth.user.role == Role.bos || auth.user.role == Role.admin);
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
    final requiresSelection =
        auth is AuthLoggedIn &&
        (auth.user.role == Role.bos || auth.user.role == Role.admin);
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
        // Filial belgisi nomda: server matoni filialga ajratmaydi.
        final auth = _ref.read(authProvider);
        final branch =
            auth is AuthLoggedIn &&
                auth.user.role != Role.bos &&
                auth.user.role != Role.admin
            ? auth.user.branch
            : branchId;
        final nomi = branch == null ? name.trim() : '${name.trim()} [$branch]';
        final r = await _dio.post(
          '/matolar',
          data: {'nomi': nomi, 'olchov': 'kg', 'rang_id': ?colorId},
        );
        _ref.invalidate(fabricsProvider);
        final data = r.data;
        return data is Map ? (data['id'] as num?)?.toInt() : null;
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
  final role = auth is AuthLoggedIn ? auth.user.role : null;
  // Bos/admin barcha filiallarni ko'radi; qolgan filialli foydalanuvchilar
  // faqat o'z matosi va umumiy (belgisiz) matoni ko'radi.
  if (role == Role.bos || role == Role.admin || role == null) return all;
  if (branch == null) return all.where((f) => f.branchId == null).toList();
  return [
    for (final f in all)
      if (f.branchId == null || f.branchId == branch) f,
  ];
});
