import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utils/format.dart';
import '../domain/cost_engine.dart';
import 'finance_repository.dart';

/// Tanlangan davr foydasi (serverda hisoblanadi). Kalit — filial (null:
/// umumiy). Foyda = tushum − sotilganlar tannarxi − xarajatlar − brak.
final profitReportProvider = FutureProvider.autoDispose
    .family<ProfitReport?, int?>((ref, branchId) async {
      if (!ref.watch(apiModeProvider)) return null;
      final r = financeRange(
        ref.watch(financePeriodProvider),
        selectedDate: ref.watch(financeSelectedDateProvider),
      );
      final dio = ref.watch(dioProvider);
      return apiCall(
        () async => ProfitReport.fromJson(
          (await dio.get(
                '/hisobotlar/foyda',
                queryParameters: {
                  'dan': apiDate(r.from),
                  'gacha': apiDate(r.to),
                  'filial_id': ?branchId,
                },
              )).data
              as Map<String, dynamic>,
        ),
      );
    });
