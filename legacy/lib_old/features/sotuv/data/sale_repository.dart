import 'dart:convert';

import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../moliya/data/money_refresh.dart';
import '../../../core/sync/offline_writer.dart';
import '../../../data/local/database_provider.dart';

import 'package:uuid/uuid.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utils/format.dart';
import '../../buyurtma/data/order_repository.dart';
import '../../../data/demo/demo_deps.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/sale_models.dart';

abstract class SaleRepository {
  /// Tayyor mahsulot qoldig'i. [branchId] berilsa — faqat shu filial ombori
  /// (sotuv shu filialdan bo'ladi), aks holda hamma filiallar jami.
  Future<List<StockRow>> stock({int? branchId});
  Future<List<Customer>> customers({String? query});
  Future<Customer> addCustomer(String name);
  Future<void> renameCustomer(int id, String name);
  Future<void> deleteCustomer(int id);
  Future<void> addSale(SaleDraft draft, {int? branchId});

  /// Komplekt sotuvi: [types] qismlarining hammasi bitta so'rovda, [draft]
  /// narxi — 1 komplekt narxi (server qismlarga tannarx ulushi bo'yicha
  /// bo'ladi va tannarxdan arzon bo'lsa qaytaradi).
  Future<void> addKitSale(SaleDraft draft, List<int> types, {int? branchId});
  Future<List<SaleRecord>> sales();
  Future<void> updateSale(
    int id, {
    int? quantity,
    int? customerId,
    String? note,
    Decimal? price,
  });
  Future<void> deleteSale(int id);

  /// Komplekt narxi (faqat bos): butun komplekt uchun, qismlarga server bo'ladi.
  Future<void> setKitPrice(List<SaleRecord> rows, Decimal price);
}

class DemoSaleRepository implements SaleRepository {
  DemoSaleRepository(this._d);
  final DemoDeps _d;

  void _adjustStock({
    required int modelId,
    required int typeId,
    required int? colorId,
    required int? sizeId,
    required int delta,
  }) => _d.store.adjustStock(
    modelId: modelId,
    typeId: typeId,
    colorId: colorId,
    sizeId: sizeId,
    delta: delta,
  );

  @override
  Future<List<StockRow>> stock({int? branchId}) async =>
      _d.store.stock.where((s) => s.quantity > 0).toList();

  @override
  Future<List<Customer>> customers({String? query}) async {
    final q = (query ?? '').trim().toLowerCase();
    return _d.store.customers
        .where((c) => q.isEmpty || c.name.toLowerCase().contains(q))
        .toList();
  }

  @override
  Future<Customer> addCustomer(String name) async {
    final c = Customer(id: _d.store.nextId(), name: name.trim());
    _d.store.customers.add(c);
    _d.notify();
    return c;
  }

  @override
  Future<void> renameCustomer(int id, String name) async {
    final list = _d.store.customers;
    final i = list.indexWhere((c) => c.id == id);
    if (i < 0) throw const ApiException(status: 404);
    list[i] = Customer(id: id, name: name.trim(), phone: list[i].phone);
    _d.notify();
  }

  @override
  Future<void> deleteCustomer(int id) async {
    _d.store.customers.removeWhere((c) => c.id == id);
    _d.notify();
  }

  @override
  Future<void> addSale(SaleDraft d, {int? branchId}) async {
    if (d.quantity <= 0) {
      throw const ApiException(
        status: 400,
        detail: 'Сони 0 дан катта бўлиши керак',
      );
    }
    _adjustStock(
      modelId: d.modelId,
      typeId: d.typeId,
      colorId: d.colorId,
      sizeId: d.sizeId,
      delta: -d.quantity,
    );
    _d.store.sales.add(
      SaleRecord(
        id: _d.store.nextId(),
        date: tashkentToday(),
        modelId: d.modelId,
        typeId: d.typeId,
        colorId: d.colorId,
        sizeId: d.sizeId,
        quantity: d.quantity,
        customerId: d.customerId,
        note: d.note,
        price: d.price,
      ),
    );
    _d.notify();
  }

  @override
  Future<void> addKitSale(SaleDraft d, List<int> types, {int? branchId}) async {
    final price = d.price;
    for (final (i, t) in types.indexed) {
      // Demo: narx teng bo'linadi, qoldiq oxirgi qismga.
      Decimal? part;
      if (price != null) {
        final share = (price / Decimal.fromInt(types.length)).toDecimal(
          scaleOnInfinitePrecision: 2,
        );
        part = i == types.length - 1
            ? price - share * Decimal.fromInt(types.length - 1)
            : share;
      }
      await addSale(
        SaleDraft(
          modelId: d.modelId,
          typeId: t,
          colorId: d.colorId,
          sizeId: d.sizeId,
          quantity: d.quantity,
          customerId: d.customerId,
          orderId: d.orderId,
          note: d.note,
          price: part,
        ),
        branchId: branchId,
      );
    }
  }

  @override
  Future<void> setKitPrice(List<SaleRecord> rows, Decimal price) async {
    for (final (i, s) in rows.indexed) {
      final share = (price / Decimal.fromInt(rows.length)).toDecimal(
        scaleOnInfinitePrecision: 2,
      );
      await updateSale(
        s.id,
        price: i == rows.length - 1
            ? price - share * Decimal.fromInt(rows.length - 1)
            : share,
      );
    }
  }

  @override
  Future<List<SaleRecord>> sales() async => _d.store.sales.reversed.toList();

  @override
  Future<void> updateSale(
    int id, {
    int? quantity,
    int? customerId,
    String? note,
    Decimal? price,
  }) async {
    final i = _d.store.sales.indexWhere((s) => s.id == id);
    if (i < 0) throw const ApiException(status: 404);
    final s = _d.store.sales[i];
    final nextQuantity = quantity ?? s.quantity;
    if (nextQuantity <= 0) {
      throw const ApiException(
        status: 400,
        detail: 'Сони 0 дан катта бўлиши керак',
      );
    }
    _adjustStock(
      modelId: s.modelId,
      typeId: s.typeId,
      colorId: s.colorId,
      sizeId: s.sizeId,
      delta: s.quantity - nextQuantity,
    );
    _d.store.sales[i] = SaleRecord(
      id: s.id,
      date: s.date,
      modelId: s.modelId,
      typeId: s.typeId,
      colorId: s.colorId,
      sizeId: s.sizeId,
      quantity: nextQuantity,
      customerId: customerId ?? s.customerId,
      note: note ?? s.note,
      price: price ?? s.price,
    );
    _d.notify();
  }

  @override
  Future<void> deleteSale(int id) async {
    final i = _d.store.sales.indexWhere((s) => s.id == id);
    if (i < 0) throw const ApiException(status: 404);
    final sale = _d.store.sales[i];
    _adjustStock(
      modelId: sale.modelId,
      typeId: sale.typeId,
      colorId: sale.colorId,
      sizeId: sale.sizeId,
      delta: sale.quantity,
    );
    _d.store.sales.removeAt(i);
    _d.notify();
  }
}

class ApiSaleRepository implements SaleRepository {
  ApiSaleRepository(this._ref);
  final Ref _ref;

  Dio get _dio => _ref.read(dioProvider);

  void _refresh() {
    _ref.invalidate(stockProvider);
    _ref.invalidate(customersProvider);
    _ref.invalidate(salesProvider);
    _ref.invalidate(ordersProvider); // zakazdagi "sotilgan" soni
    refreshMoneyViews(_ref);
  }

  @override
  Future<List<StockRow>> stock({int? branchId}) => apiCall(() async {
    final rows = asRows(
      (await _dio.get(
        '/ombor/tayyor-mahsulot',
        queryParameters: {'filial_id': ?branchId},
      )).data,
    );
    // Navbatdagi (yuborilmagan) sotuvlar qoldiqdan ayriladi: bir mahsulot
    // internetsiz ikki marta sotilib ketmasin.
    final queued = <(int, int, int?, int?), int>{};
    for (final op
        in await _ref
            .read(databaseProvider)
            .pendingOpsFor('POST', '/sotuvlar')) {
      if (op.body == null) continue;
      final b = jsonDecode(op.body!) as Map<String, dynamic>;
      // Boshqa filialga navbatdagi sotuv bu filial qoldig'iga tegmaydi.
      if (branchId != null && asInt(b['filial_id']) != branchId) continue;
      final k = (
        asInt(b['model_id']) ?? 0,
        asInt(b['tur_id']) ?? 0,
        asInt(b['rang_id']),
        asInt(b['razmer_id']),
      );
      queued[k] = (queued[k] ?? 0) + (asInt(b['soni']) ?? 0);
    }
    return [
      for (final j in rows)
        StockRow(
          modelId: asInt(j['model_id']) ?? 0,
          typeId: asInt(j['tur_id']) ?? 0,
          colorId: asInt(j['rang_id']),
          sizeId: asInt(j['razmer_id']),
          quantity:
              (asInt(j['qoldiq'] ?? j['soni']) ?? 0) -
              (queued[(
                    asInt(j['model_id']) ?? 0,
                    asInt(j['tur_id']) ?? 0,
                    asInt(j['rang_id']),
                    asInt(j['razmer_id']),
                  )] ??
                  0),
        ),
    ].where((s) => s.quantity > 0).toList();
  });

  @override
  Future<List<Customer>> customers({String? query}) => apiCall(() async {
    final q = (query ?? '').trim();
    final r = await _dio.get(
      '/mijozlar',
      queryParameters: {if (q.isNotEmpty) 'qidiruv': q},
    );
    return [
      for (final j in asRows(r.data))
        Customer(
          id: asInt(j['id']) ?? 0,
          name: j['nomi']?.toString() ?? '',
          phone: j['telefon']?.toString(),
        ),
    ];
  });

  @override
  Future<Customer> addCustomer(String name) => apiCall(() async {
    final r = await _dio.post(
      '/mijozlar',
      data: {'uuid': const Uuid().v4(), 'nomi': name.trim()},
    );
    _refresh();
    final j = r.data as Map<String, dynamic>;
    return Customer(
      id: asInt(j['id']) ?? 0,
      name: j['nomi']?.toString() ?? name,
    );
  });

  @override
  Future<void> renameCustomer(int id, String name) => apiCall(() async {
    await _dio.put('/mijozlar/$id', data: {'nomi': name.trim()});
    _refresh();
  });

  @override
  Future<void> deleteCustomer(int id) => apiCall(() async {
    await _dio.delete('/mijozlar/$id');
    _refresh();
  });

  @override
  Future<void> addSale(SaleDraft d, {int? branchId}) async {
    final auth = _ref.read(authProvider);
    final effectiveBranchId =
        branchId ?? (auth is AuthLoggedIn ? auth.user.branch : null);
    if (effectiveBranchId == null || effectiveBranchId <= 0) {
      throw const ApiException(
        status: 400,
        detail: 'Akkauntga filial biriktirilmagan (filial_id)',
      );
    }
    // Internet bo'lmasa navbatga tushadi (uuid bor — takror yozilmaydi).
    final r = await _ref.read(offlineWriterProvider).send('POST', '/sotuvlar', {
      'uuid': const Uuid().v4(),
      'filial_id': effectiveBranchId,
      'model_id': d.modelId,
      'tur_id': d.typeId,
      'rang_id': ?d.colorId,
      'razmer_id': ?d.sizeId,
      'soni': d.quantity,
      'mijoz_id': ?d.customerId,
      'buyurtma_id': ?d.orderId,
      'sana': apiDate(tashkentToday()),
      if (d.note != null && d.note!.isNotEmpty) 'izoh': d.note,
      if (d.price != null) 'narx': d.price.toString(),
    });
    _refresh();
    if (r is Queued) throw const QueuedWrite();
  }

  @override
  Future<void> addKitSale(SaleDraft d, List<int> types, {int? branchId}) async {
    final auth = _ref.read(authProvider);
    final effectiveBranchId =
        branchId ?? (auth is AuthLoggedIn ? auth.user.branch : null);
    if (effectiveBranchId == null || effectiveBranchId <= 0) {
      throw const ApiException(
        status: 400,
        detail: 'Akkauntga filial biriktirilmagan (filial_id)',
      );
    }
    final r = await _ref.read(offlineWriterProvider).send(
      'POST',
      '/sotuvlar/komplekt',
      {
        'uuid': const Uuid().v4(),
        'filial_id': effectiveBranchId,
        'model_id': d.modelId,
        'rang_id': ?d.colorId,
        'razmer_id': ?d.sizeId,
        'soni': d.quantity,
        'qismlar': [
          for (final t in types) {'tur_id': t},
        ],
        'komplekt_narx': (d.price ?? Decimal.zero).toString(),
        'mijoz_id': ?d.customerId,
        'buyurtma_id': ?d.orderId,
        'sana': apiDate(tashkentToday()),
        if (d.note != null && d.note!.isNotEmpty) 'izoh': d.note,
      },
    );
    _refresh();
    if (r is Queued) throw const QueuedWrite();
  }

  @override
  Future<List<SaleRecord>> sales() => apiCall(() async {
    // Server bir so'rovda ko'pi bilan 1000 ta beradi: eng eski sanadan
    // orqaga sahifalab hammasi olinadi.
    final byId = <Object?, Map<String, dynamic>>{};
    Map<String, Object> query = const {};
    for (var page = 0; page < 50; page++) {
      final batch = asRows(
        (await _dio.get(
          '/sotuvlar',
          queryParameters: {...query, 'limit': 1000},
        )).data,
      );
      final before = byId.length;
      for (final j in batch) {
        byId[j['id']] = j;
      }
      if (batch.length < 1000 || byId.length == before) break;
      final oldest = batch
          .map((j) => j['sana'].toString())
          .reduce((a, b) => a.compareTo(b) <= 0 ? a : b);
      query = {'gacha': oldest};
    }
    final rows = byId.values.toList();
    return [
      for (final j in rows)
        SaleRecord(
          id: asInt(j['id']) ?? 0,
          date: parseDay(j['sana']?.toString() ?? apiDate(tashkentToday())),
          modelId: asInt(j['model_id']) ?? 0,
          typeId: asInt(j['tur_id']) ?? 0,
          colorId: asInt(j['rang_id']),
          sizeId: asInt(j['razmer_id']),
          quantity: asInt(j['soni']) ?? 0,
          customerId: asInt(j['mijoz_id']),
          note: j['izoh']?.toString(),
          price: j['narx'] == null ? null : dec(j['narx']),
          branchId: asInt(j['filial_id']),
          costSnapshot: j['cost_price_snapshot'] == null
              ? null
              : dec(j['cost_price_snapshot']),
          kitId: j['komplekt_uuid']?.toString(),
        ),
    ];
  });

  @override
  Future<void> updateSale(
    int id, {
    int? quantity,
    int? customerId,
    String? note,
    Decimal? price,
  }) => apiCall(() async {
    await _dio.put(
      '/sotuvlar/$id',
      data: {
        'soni': ?quantity,
        'mijoz_id': ?customerId,
        'izoh': ?note,
        if (price != null) 'narx': price.toString(),
      },
    );
    _refresh();
  });

  @override
  Future<void> deleteSale(int id) => apiCall(() async {
    await _dio.delete('/sotuvlar/$id');
    _refresh();
  });

  @override
  Future<void> setKitPrice(List<SaleRecord> rows, Decimal price) =>
      apiCall(() async {
        await _dio.put(
          '/sotuvlar/komplekt/${rows.first.kitId}',
          data: {'komplekt_narx': price.toString()},
        );
        _refresh();
      });
}

final saleRepositoryProvider = Provider<SaleRepository>(
  (ref) => ref.watch(apiModeProvider)
      ? ApiSaleRepository(ref)
      : DemoSaleRepository(demoDeps(ref)),
);

final stockProvider = FutureProvider<List<StockRow>>(
  (ref) => ref.watch(saleRepositoryProvider).stock(),
);

/// Bitta filial ombori (sotuv oynasi: sotuv shu filialdan chiqadi). null —
/// hamma filiallar jami ([stockProvider]). [stockProvider] yangilansa bu ham.
final branchStockProvider = FutureProvider.family<List<StockRow>, int?>((
  ref,
  branchId,
) async {
  final all = await ref.watch(stockProvider.future);
  if (branchId == null) return all;
  return ref.watch(saleRepositoryProvider).stock(branchId: branchId);
});
final customersProvider = FutureProvider.family<List<Customer>, String>(
  (ref, q) => ref.watch(saleRepositoryProvider).customers(query: q),
);
final salesProvider = FutureProvider<List<SaleRecord>>(
  (ref) => ref.watch(saleRepositoryProvider).sales(),
);
