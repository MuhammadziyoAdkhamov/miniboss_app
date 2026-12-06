import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utils/format.dart';
import '../../oylik/data/salary_repository.dart';

/// Ishbay narx: model + qism (tur) + bo'lim uchun 1 dona ish haqi.
class PieceRate {
  const PieceRate({
    required this.typeId,
    required this.departmentId,
    required this.price,
  });
  final int typeId;
  final int departmentId;
  final Decimal price;
}

/// Server: /ishbay-narxlar. Yangi narx qo'shilganda server eskisini o'zi
/// yopadi va narxsiz qolgan yozuvlarga qo'llaydi (faqat bos).
final pieceRatesProvider = FutureProvider.family<List<PieceRate>, int>(
  (ref, modelId) => apiCall(
    () async => [
      for (final j in asRows(
        (await ref
                .read(dioProvider)
                .get(
                  '/ishbay-narxlar',
                  queryParameters: {
                    'model_id': modelId,
                    'faqat_amaldagi': true,
                  },
                ))
            .data,
      ))
        PieceRate(
          typeId: asInt(j['tur_id']) ?? 0,
          departmentId: asInt(j['bolim_id']) ?? 0,
          price: dec(j['narx']),
        ),
    ],
  ),
);

Future<void> setPieceRate(
  WidgetRef ref, {
  required int modelId,
  required int typeId,
  required int departmentId,
  required int price,
}) async {
  await apiCall(
    () => ref
        .read(dioProvider)
        .post(
          '/ishbay-narxlar',
          data: {
            'model_id': modelId,
            'tur_id': typeId,
            'bolim_id': departmentId,
            'narx': price,
          },
        ),
  );
  ref.invalidate(pieceRatesProvider(modelId));
  // Server yangi narxni narxsiz yozuvlarga ham qo'llaydi: oylik o'zgaradi.
  ref.invalidate(salaryReportProvider);
  ref.invalidate(mySalaryProvider);
}
