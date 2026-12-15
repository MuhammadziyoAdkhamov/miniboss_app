import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories.dart';
import '../../workers/domain/worker.dart';
import '../domain/payroll.dart';

/// Oy hisobi: (oy `YYYY-MM`, filial).
final payrollMonthProvider =
    FutureProvider.family<Payroll, (String, int?)>((ref, arg) {
      return ref
          .watch(payrollRepositoryProvider)
          .month(arg.$1, filialId: arg.$2);
    });

/// Hodim tafsiloti: (hodim, oy `YYYY-MM`).
final workerPayrollProvider =
    FutureProvider.family<WorkerPayroll, (int, String)>((ref, arg) {
      return ref.watch(payrollRepositoryProvider).worker(arg.$1, arg.$2);
    });

/// Forma uchun faol hodimlar (filial bo'yicha).
final activeWorkersProvider =
    FutureProvider.family<List<Worker>, int?>((ref, filialId) async {
      final page = await ref.watch(workersRepositoryProvider).list({
        'is_active': true,
        'filial_id': ?filialId,
        'limit': 500,
      });
      return page.items;
    });

/// Avans/oylik saqlangandan keyin hisoblarni yangilash.
void invalidatePayroll(WidgetRef ref) {
  ref.invalidate(payrollMonthProvider);
  ref.invalidate(workerPayrollProvider);
}
