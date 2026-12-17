import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/crud.dart';
import '../core/api/dio_client.dart';
import '../core/api/page.dart';
import '../core/auth/user.dart';
import '../features/activity/domain/activity.dart';
import '../features/batches/domain/batch.dart';
import '../features/expenses/domain/expense.dart';
import '../features/models/domain/garment_model.dart';
import '../features/payroll/domain/payroll.dart';
import '../features/sales/domain/sale.dart';
import '../features/workers/domain/worker.dart';

final usersRepositoryProvider = Provider<UsersRepository>(
  (ref) => UsersRepository(ref.watch(apiClientProvider)),
);

class UsersRepository extends CrudRepository<User> {
  UsersRepository(ApiClient api) : super(api, '/users', User.fromJson);

  Future<void> resetPassword(int id, String password) => api.post<dynamic>(
    '/users/$id/reset-password',
    data: {'password': password},
  );
}

final expensesRepositoryProvider = Provider<CrudRepository<Expense>>(
  (ref) => CrudRepository(
    ref.watch(apiClientProvider),
    '/expenses',
    Expense.fromJson,
  ),
);

final workersRepositoryProvider = Provider<CrudRepository<Worker>>(
  (ref) =>
      CrudRepository(ref.watch(apiClientProvider), '/workers', Worker.fromJson),
);

final clientsRepositoryProvider = Provider<CrudRepository<Client>>(
  (ref) =>
      CrudRepository(ref.watch(apiClientProvider), '/clients', Client.fromJson),
);

final activityRepositoryProvider = Provider<CrudRepository<ActivityEntry>>(
  (ref) => CrudRepository(
    ref.watch(apiClientProvider),
    '/activity',
    ActivityEntry.fromJson,
  ),
);

final modelsRepositoryProvider = Provider<ModelsRepository>(
  (ref) => ModelsRepository(ref.watch(apiClientProvider)),
);

class ModelsRepository extends CrudRepository<GarmentModel> {
  ModelsRepository(ApiClient api)
    : super(api, '/models', GarmentModel.fromJson);

  Future<GarmentModel> uploadPhoto(int id, Uint8List bytes) async =>
      GarmentModel.fromJson(
        await uploadImage(api, '/models/$id/photo', bytes, 'model_$id.jpg'),
      );
}

final batchesRepositoryProvider = Provider<BatchesRepository>(
  (ref) => BatchesRepository(ref.watch(apiClientProvider)),
);

class BatchesRepository {
  BatchesRepository(this.api);

  final ApiClient api;

  late final _crud = CrudRepository<Batch>(api, '/batches', Batch.fromJson);

  Future<PageOut<Batch>> list(Map<String, dynamic> q) => _crud.list(q);

  Future<BatchDetail> detail(int id) async =>
      BatchDetail.fromJson(await api.get<Map<String, dynamic>>('/batches/$id'));

  Future<BatchDetail> create(Map<String, dynamic> body, String key) async =>
      BatchDetail.fromJson(
        await api.post<Map<String, dynamic>>(
          '/batches',
          data: body,
          idempotencyKey: key,
        ),
      );

  Future<BatchDetail> patch(int id, Map<String, dynamic> body) async =>
      BatchDetail.fromJson(
        await api.patch<Map<String, dynamic>>('/batches/$id', data: body),
      );

  /// Bichuv rasmi (eski rasm o'rniga yangisi).
  Future<BatchDetail> uploadPhoto(int id, Uint8List bytes) async =>
      BatchDetail.fromJson(
        await uploadImage(api, '/batches/$id/photo', bytes, 'batch_$id.jpg'),
      );

  Future<BatchDetail> deletePhoto(int id) async => BatchDetail.fromJson(
    await api.delete<Map<String, dynamic>>('/batches/$id/photo'),
  );

  Future<void> delete(int id) => api.delete<dynamic>('/batches/$id');

  /// Bichuvda qolgani chiqmaydi: ish yopiladi (brak emas).
  Future<void> closeCut(int id, String key) =>
      api.post<dynamic>('/batches/$id/close-cut', idempotencyKey: key);

  Future<BatchDetail> setOverhead(int id, int overheadUzs) async =>
      BatchDetail.fromJson(
        await api.put<Map<String, dynamic>>(
          '/batches/$id/overhead',
          data: {'overhead_uzs': overheadUzs},
        ),
      );

  /// "Bajarildi": bir nechta hodim yozuvi. Javobda yangilangan partiya.
  Future<BatchDetail> addWorks(
    int batchId,
    Map<String, dynamic> body,
    String key,
  ) async {
    final json = await api.post<Map<String, dynamic>>(
      '/batches/$batchId/stage-works',
      data: body,
      idempotencyKey: key,
    );
    return BatchDetail.fromJson(json['batch'] as Map<String, dynamic>);
  }

  Future<void> patchWork(int workId, Map<String, dynamic> body) =>
      api.patch<dynamic>('/stage-works/$workId', data: body);

  Future<void> deleteWork(int workId) =>
      api.delete<dynamic>('/stage-works/$workId');

  Future<List<StageWork>> works(Map<String, dynamic> q) async {
    final json = await api.get<Map<String, dynamic>>('/stage-works', query: q);
    return [
      for (final e in (json['items'] as List<dynamic>))
        StageWork.fromJson(e as Map<String, dynamic>),
    ];
  }

  Future<void> addDefect(int batchId, Map<String, dynamic> body, String key) =>
      api.post<dynamic>(
        '/batches/$batchId/defects',
        data: body,
        idempotencyKey: key,
      );

  Future<void> deleteDefect(int id) => api.delete<dynamic>('/defects/$id');
}

final salesRepositoryProvider = Provider<SalesRepository>(
  (ref) => SalesRepository(ref.watch(apiClientProvider)),
);

class SalesRepository {
  SalesRepository(this.api);

  final ApiClient api;

  late final sales = CrudRepository<Sale>(api, '/sales', Sale.fromJson);

  late final moves = CrudRepository<StockMove>(
    api,
    '/stock/moves',
    StockMove.fromJson,
  );

  Future<List<StockRow>> stock({int? filialId, int? modelId}) async {
    final list = await api.get<List<dynamic>>(
      '/stock',
      query: {'filial_id': filialId, 'model_id': modelId},
    );
    return [for (final e in list) StockRow.fromJson(e as Map<String, dynamic>)];
  }

  Future<List<SellerStockRow>> sellerStock({int? filialId}) async {
    final list = await api.get<List<dynamic>>(
      '/seller/stock',
      query: {'filial_id': filialId},
    );
    return [
      for (final e in list) SellerStockRow.fromJson(e as Map<String, dynamic>),
    ];
  }

  Future<void> setPrice(int modelId, String price, String currency) =>
      api.put<dynamic>(
        '/seller/prices/$modelId',
        data: {'price': price, 'currency': currency},
      );

  Future<Sale> cancel(int id) async =>
      Sale.fromJson(await api.post<Map<String, dynamic>>('/sales/$id/cancel'));
}

final payrollRepositoryProvider = Provider<PayrollRepository>(
  (ref) => PayrollRepository(ref.watch(apiClientProvider)),
);

class PayrollRepository {
  PayrollRepository(this.api);

  final ApiClient api;

  late final advances = CrudRepository<Advance>(
    api,
    '/advances',
    Advance.fromJson,
  );

  late final payments = CrudRepository<SalaryPayment>(
    api,
    '/salary-payments',
    SalaryPayment.fromJson,
  );

  Future<Payroll> month(String month, {int? filialId}) async =>
      Payroll.fromJson(
        await api.get<Map<String, dynamic>>(
          '/payroll',
          query: {'month': month, 'filial_id': filialId},
        ),
      );

  Future<WorkerPayroll> worker(int workerId, String month) async =>
      WorkerPayroll.fromJson(
        await api.get<Map<String, dynamic>>(
          '/payroll/$workerId',
          query: {'month': month},
        ),
      );
}

final statsRepositoryProvider = Provider<StatsRepository>(
  (ref) => StatsRepository(ref.watch(apiClientProvider)),
);

/// `/stats/*` javoblari Swagger'da sxemasiz — xom JSON qaytariladi.
class StatsRepository {
  StatsRepository(this.api);

  final ApiClient api;

  Future<dynamic> get(String name, Map<String, dynamic> q) =>
      api.get<dynamic>('/stats/$name', query: q);
}
