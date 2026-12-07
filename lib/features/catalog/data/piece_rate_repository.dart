import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_exception.dart';
import '../../../core/network/api_mode.dart';
import '../../../core/network/dio_provider.dart';
import '../../../core/utils/format.dart';
import '../../oylik/data/salary_repository.dart';
import '../../ish_yozish/domain/work_models.dart';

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

typedef SetPriceAllocation = ({int typeId, int departmentId, int price});

List<SetPriceAllocation> distributeSetPrice({
  required int amount,
  required List<int> typeIds,
  required List<Department> departments,
  required int selectedBranchId,
  required String departmentsNeedBranch,
  required String noPriceTargets,
}) {
  final eligible = departments
      .where(
        (d) =>
            selectedBranchId == 0 ||
            d.branchId == null ||
            d.branchId == selectedBranchId,
      )
      .toList();
  final branchIds = eligible.map((d) => d.branchId).whereType<int>().toSet();
  if (selectedBranchId == 0 &&
      branchIds.isNotEmpty &&
      eligible.any((d) => d.branchId == null)) {
    throw ApiException(status: 400, detail: departmentsNeedBranch);
  }

  final groups = <int?, List<Department>>{};
  for (final department in eligible) {
    final groupId = selectedBranchId == 0
        ? department.branchId
        : selectedBranchId;
    groups.putIfAbsent(groupId, () => []).add(department);
  }

  final allocations = <SetPriceAllocation>[];
  for (final group in groups.values) {
    final combinations = [
      for (final department in group)
        for (final typeId in typeIds)
          (departmentId: department.id, typeId: typeId),
    ];
    if (combinations.isEmpty) continue;
    final each = amount ~/ combinations.length;
    final remainder = amount % combinations.length;
    for (var i = 0; i < combinations.length; i++) {
      final item = combinations[i];
      allocations.add((
        typeId: item.typeId,
        departmentId: item.departmentId,
        price: each + (i < remainder ? 1 : 0),
      ));
    }
  }
  if (allocations.isEmpty) {
    throw ApiException(status: 400, detail: noPriceTargets);
  }
  return allocations;
}

Future<void> setModelSetPrice(
  WidgetRef ref, {
  required int modelId,
  required int amount,
  required List<int> typeIds,
  required List<Department> departments,
  required int selectedBranchId,
  required String departmentsNeedBranch,
  required String noPriceTargets,
}) async {
  final allocations = distributeSetPrice(
    amount: amount,
    typeIds: typeIds,
    departments: departments,
    selectedBranchId: selectedBranchId,
    departmentsNeedBranch: departmentsNeedBranch,
    noPriceTargets: noPriceTargets,
  );
  final results = await Future.wait([
    for (final allocation in allocations)
      setPieceRate(
        ref,
        modelId: modelId,
        typeId: allocation.typeId,
        departmentId: allocation.departmentId,
        price: allocation.price,
      ).then<Object?>((_) => null, onError: (Object error) => error),
  ]);
  final failed = results.whereType<Object>().firstOrNull;
  if (failed != null) throw failed;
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

/// Server shu foydalanuvchiga ishbay narxlarni beradimi (bos, admin; backend
/// ochsa boshqaruvchi ham). 403 — tugma va oylik yashiriladi.
final ratesAllowedProvider = FutureProvider<bool>((ref) async {
  try {
    await apiCall(
      () => ref
          .read(dioProvider)
          .get('/ishbay-narxlar', queryParameters: {'limit': 1}),
    );
    return true;
  } on ApiException catch (e) {
    if (e.status == 403) return false;
    rethrow;
  }
});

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
