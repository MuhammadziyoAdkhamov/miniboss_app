import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/dio_provider.dart';
import '../../moliya/data/cost_repository.dart';
import '../../oylik/data/salary_repository.dart';
import '../domain/model_prices.dart';
import 'piece_rate_repository.dart';

/// GET /modellar/{id}/narxlar — bosqich narxlari, qo'shimcha xizmat, DTF
/// (faqat bos, API rejimida).
final modelPricesProvider = FutureProvider.autoDispose.family<ModelPrices, int>(
  (ref, modelId) async {
    final dio = ref.watch(dioProvider);
    final res = await apiCall(
      () => dio.get<dynamic>('/modellar/$modelId/narxlar'),
    );
    final data = res.data;
    return data is Map<String, dynamic>
        ? ModelPrices.fromJson(data)
        : ModelPrices();
  },
);

/// PUT /modellar/{id}/narxlar: server har bo'lim va qism uchun ishbay narxni
/// (asosiy + qo'shimcha xizmat, qismlarga bo'lib) o'zi yozadi.
Future<void> saveModelPrices(
  WidgetRef ref,
  int modelId,
  Map<String, dynamic> body,
) async {
  final dio = ref.read(dioProvider);
  await apiCall(
    () => dio.put<dynamic>('/modellar/$modelId/narxlar', data: body),
  );
  ref.invalidate(modelPricesProvider(modelId));
  ref.invalidate(pieceRatesProvider(modelId));
  ref.invalidate(modelCostsProvider);
  // Yangi narx narxsiz yozuvlarga ham qo'llanadi: oylik o'zgaradi.
  ref.invalidate(salaryReportProvider);
  ref.invalidate(mySalaryProvider);
}
