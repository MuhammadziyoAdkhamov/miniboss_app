import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/dio_client.dart';
import '../../../core/format/date.dart';
import '../../../data/repositories.dart';
import '../../workers/domain/worker.dart';
import '../domain/pay_half.dart';
import '../domain/payroll.dart';

/// Oy hisobi: (oy `YYYY-MM`, filial). Ekran har ochilganda yangidan olinadi.
final payrollMonthProvider = FutureProvider.autoDispose
    .family<Payroll, (String, int?)>((ref, arg) {
      return ref
          .watch(payrollRepositoryProvider)
          .month(arg.$1, filialId: arg.$2);
    });

/// Oy hisobi va uning 1–15 qismi (hodim → yig'indi). Birga olinadi:
/// ikkalasi har xil paytdagi son bo'lib qolmasin.
class HalvedPayroll {
  const HalvedPayroll(this.payroll, this.first, [this.firstError]);

  final Payroll payroll;

  /// null — 1–15 yozuvlari olinmadi ([firstError]); butun oy ko'rinaveradi.
  final Map<int, FirstHalf>? first;
  final Object? firstError;
}

/// (oy `YYYY-MM`, filial).
final halvedPayrollProvider = FutureProvider.autoDispose
    .family<HalvedPayroll, (String, int?)>((ref, arg) async {
      final (month, filial) = arg;
      final api = ref.watch(apiClientProvider);
      final repo = ref.watch(payrollRepositoryProvider);
      Object? failed;
      final half = _firstHalf(api, month).then<Map<int, FirstHalf>?>(
        (v) => v,
        onError: (Object e) {
          failed = e;
          return null;
        },
      );
      final payroll = await repo.month(month, filialId: filial);
      return HalvedPayroll(payroll, await half, failed);
    });

/// 1–15 kunlardagi ish, avans va berilgan oylik. Filial berilmaydi: hodim
/// boshqa filialda ishlagan bo'lsa ham o'z hisobiga tushadi.
Future<Map<int, FirstHalf>> _firstHalf(ApiClient api, String month) async {
  final days = {'from': '$month-01', 'to': '$month-15'};
  final start = DateTime.parse('$month-01');
  final lists = await Future.wait([
    _allPages(api, '/stage-works', days),
    _allPages(api, '/advances', days),
    // Oylik oldinroq berilgan bo'lishi mumkin.
    _allPages(api, '/salary-payments', {
      ...days,
      'from': apiDate(DateTime(start.year, start.month - 1)),
    }),
  ]);
  final out = <int, FirstHalf>{};
  FirstHalf of(Map<String, dynamic> x) =>
      out.putIfAbsent((x['worker_id'] as num).toInt(), FirstHalf.new);
  int sum(Map<String, dynamic> x) => (x['amount_uzs'] as num? ?? 0).toInt();
  for (final x in lists[0]) {
    of(x)
      ..qty += (x['qty'] as num? ?? 0).toInt()
      ..earned += sum(x);
  }
  for (final x in lists[1]) {
    of(x).advances += sum(x);
  }
  for (final x in lists[2]) {
    if (paidInFirstHalf('${x['period']}', '${x['date']}', month)) {
      of(x).paid += sum(x);
    }
  }
  return out;
}

Future<List<Map<String, dynamic>>> _allPages(
  ApiClient api,
  String path,
  Map<String, dynamic> query,
) async {
  final out = <Map<String, dynamic>>[];
  for (var page = 1; ; page++) {
    final json = await api.get<Map<String, dynamic>>(
      path,
      query: {...query, 'page': page, 'limit': 500},
    );
    final items = (json['items'] as List<dynamic>).cast<Map<String, dynamic>>();
    out.addAll(items);
    final total = (json['total'] as num?)?.toInt() ?? 0;
    if (items.isEmpty || out.length >= total) return out;
  }
}

/// Hodim tafsiloti: (hodim, oy `YYYY-MM`).
final workerPayrollProvider = FutureProvider.autoDispose
    .family<WorkerPayroll, (int, String)>((ref, arg) {
      return ref.watch(payrollRepositoryProvider).worker(arg.$1, arg.$2);
    });

/// Forma uchun faol hodimlar (filial bo'yicha).
final activeWorkersProvider = FutureProvider.autoDispose
    .family<List<Worker>, int?>((ref, filialId) async {
      final page = await ref.watch(workersRepositoryProvider).list({
        'is_active': true,
        'filial_id': ?filialId,
        'limit': 500,
      });
      return page.items;
    });

/// Avans, oylik yoki ish yozilgandan keyin hisoblarni yangilash.
void invalidatePayroll(WidgetRef ref) {
  ref.invalidate(payrollMonthProvider);
  ref.invalidate(halvedPayrollProvider);
  ref.invalidate(workerPayrollProvider);
}
