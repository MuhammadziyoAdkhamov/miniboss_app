import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utils/format.dart';
import '../../../data/demo/demo_deps.dart';
import '../../auth/domain/user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/order_models.dart';

abstract class OrderRepository {
  Future<List<Order>> orders();
  Future<Order> order(int id);
  Future<void> create({
    required int modelId,
    required int plan,
    String? customerName,
    DateTime? deadline,
    String? note,
    List<OrderLine> lines,
    int? branchId,
  });
  Future<void> setStatus(int id, OrderStatus status);
  Future<void> delete(int id);
}

class DemoOrderRepository implements OrderRepository {
  DemoOrderRepository(this._d);
  final DemoDeps _d;

  @override
  Future<List<Order>> orders() async => _d.store.orders.toList();

  @override
  Future<Order> order(int id) async {
    final o = _d.store.orders.where((e) => e.id == id);
    if (o.isEmpty) throw const ApiException(status: 404);
    return o.first;
  }

  @override
  Future<void> create({
    required int modelId,
    required int plan,
    String? customerName,
    DateTime? deadline,
    String? note,
    List<OrderLine> lines = const [],
    int? branchId,
  }) async {
    _d.store.orders.insert(
      0,
      Order(
        id: _d.store.nextId(),
        modelId: modelId,
        customerName: customerName,
        plan: plan,
        ready: 0,
        sold: 0,
        deadline: deadline,
        status: OrderStatus.yangi,
        note: note,
        lines: lines,
        branchId: branchId,
      ),
    );
    _d.notify();
  }

  @override
  Future<void> setStatus(int id, OrderStatus status) async {
    final i = _d.store.orders.indexWhere((o) => o.id == id);
    if (i < 0) throw const ApiException(status: 404);
    final o = _d.store.orders[i];
    _d.store.orders[i] = Order(
      id: o.id,
      modelId: o.modelId,
      customerName: o.customerName,
      plan: o.plan,
      ready: o.ready,
      sold: o.sold,
      deadline: o.deadline,
      status: status,
      note: o.note,
      lines: o.lines,
      branchId: o.branchId,
    );
    _d.notify();
  }

  @override
  Future<void> delete(int id) async {
    _d.store.orders.removeWhere((o) => o.id == id);
    _d.notify();
  }
}

class ApiOrderRepository implements OrderRepository {
  ApiOrderRepository(this._ref);
  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  Future<Map<int, String>> _customerNames() async => {
    for (final c in asRows(
      (await _dio.get(
        '/mijozlar',
        queryParameters: {'faqat_faol': false},
      )).data,
    ))
      asInt(c['id']) ?? 0: c['nomi']?.toString() ?? '',
  };

  static Order _parse(Map<String, dynamic> j, [Map<int, String>? names]) {
    final status = OrderStatus.values.firstWhere(
      (s) => s.name == j['holat'],
      orElse: () => OrderStatus.yangi,
    );
    final mijoz = j['mijoz'];
    return Order(
      id: asInt(j['id']) ?? 0,
      modelId: asInt(j['model_id']) ?? 0,
      customerName: mijoz is Map
          ? mijoz['nomi']?.toString()
          : j['mijoz_nomi']?.toString() ?? names?[asInt(j['mijoz_id'])],
      plan: asInt(j['reja'] ?? j['reja_soni'] ?? j['soni']) ?? 0,
      ready: asInt(j['tayyor'] ?? j['tayyor_soni']) ?? 0,
      sold: asInt(j['sotilgan'] ?? j['sotilgan_soni']) ?? 0,
      deadline: j['muddat'] == null ? null : parseDay(j['muddat'].toString()),
      status: status,
      note: j['izoh']?.toString(),
      branchId: asInt(j['filial_id']),
      lines: [
        if (j['tarkib'] case final List rows)
          for (final r in rows.whereType<Map>())
            OrderLine(
              typeId: asInt(r['tur_id']) ?? 0,
              colorId: asInt(r['rang_id']),
              sizeId: asInt(r['razmer_id']),
              plan: asInt(r['reja']) ?? 0,
              ready: asInt(r['tayyor']) ?? 0,
            ),
      ],
    );
  }

  @override
  Future<List<Order>> orders() => apiCall(() async {
    final names = await _customerNames();
    return [
      for (final j in asRows(
        (await _dio.get(
          '/buyurtmalar',
          queryParameters: {'faqat_faol': false},
        )).data,
      ))
        _parse(j, names),
    ];
  });

  @override
  Future<Order> order(int id) => apiCall(
    () async => _parse(
      (await _dio.get('/buyurtmalar/$id')).data as Map<String, dynamic>,
      await _customerNames(),
    ),
  );

  /// Mijoz nomi bo'yicha topiladi, bo'lmasa yangi mijoz ochiladi.
  Future<int?> _customerId(String? name) async {
    final n = name?.trim() ?? '';
    if (n.length < 2) return null;
    final found = (await _customerNames()).entries
        .where((e) => e.value.toLowerCase() == n.toLowerCase())
        .firstOrNull;
    if (found != null) return found.key;
    final r = await _dio.post(
      '/mijozlar',
      data: {'uuid': const Uuid().v4(), 'nomi': n},
    );
    return asInt((r.data as Map)['id']);
  }

  @override
  Future<void> create({
    required int modelId,
    required int plan,
    String? customerName,
    DateTime? deadline,
    String? note,
    List<OrderLine> lines = const [],
    int? branchId,
  }) => apiCall(() async {
    await _dio.post(
      '/buyurtmalar',
      data: {
        'model_id': modelId,
        'mijoz_id': ?await _customerId(customerName),
        'reja_soni': plan,
        'filial_id': ?branchId,
        if (deadline != null) 'muddat': apiDate(deadline),
        if (note != null && note.trim().isNotEmpty) 'izoh': note.trim(),
        if (lines.isNotEmpty)
          'tarkib': [
            for (final x in lines)
              {
                'tur_id': x.typeId,
                'rang_id': ?x.colorId,
                'razmer_id': ?x.sizeId,
                'soni': x.plan,
              },
          ],
      },
    );
    _ref.invalidate(ordersProvider);
  });

  @override
  Future<void> setStatus(int id, OrderStatus status) => apiCall(() async {
    await _dio.put('/buyurtmalar/$id', data: {'holat': status.name});
    _ref.invalidate(ordersProvider);
    _ref.invalidate(orderProvider(id));
  });

  @override
  Future<void> delete(int id) => apiCall(() async {
    await _dio.delete('/buyurtmalar/$id');
    _ref.invalidate(ordersProvider);
  });
}

final orderRepositoryProvider = Provider<OrderRepository>(
  (ref) => ref.watch(apiModeProvider)
      ? ApiOrderRepository(ref)
      : DemoOrderRepository(demoDeps(ref)),
);
final ordersProvider = FutureProvider<List<Order>>((ref) async {
  final all = await ref.watch(orderRepositoryProvider).orders();
  final auth = ref.watch(authProvider);
  final branch = auth is AuthLoggedIn ? auth.user.branch : null;
  final role = auth is AuthLoggedIn ? auth.user.role : null;
  if (role == Role.bos || role == Role.admin || role == null) return all;
  if (branch == null) return all.where((o) => o.branchId == null).toList();
  return [
    for (final o in all)
      if (o.branchId == null || o.branchId == branch) o,
  ];
});
final orderProvider = FutureProvider.family<Order, int>(
  (ref, id) => ref.watch(orderRepositoryProvider).order(id),
);
