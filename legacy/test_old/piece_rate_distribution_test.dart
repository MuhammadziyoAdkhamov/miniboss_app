import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/network/api_exception.dart';
import 'package:miniboss/features/catalog/data/piece_rate_repository.dart';
import 'package:miniboss/features/ish_yozish/domain/work_models.dart';

void main() {
  test('set price is the full komplekt price at every department', () {
    const departments = [
      Department(1, 'Тикув', branchId: 1),
      Department(2, 'Упаковка', branchId: 1),
      Department(3, 'Тикув', branchId: 2),
      Department(4, 'Упаковка', branchId: 2),
    ];

    final rates = distributeSetPrice(
      amount: 3500,
      typeIds: [1, 2, 3],
      departments: departments,
      selectedBranchId: 0,
      departmentsNeedBranch: 'branch required',
      noPriceTargets: 'targets required',
    );

    // Har bo'limda 3 qism yig'indisi = 1 komplekt narxi.
    for (final department in departments) {
      expect(
        rates
            .where((rate) => rate.departmentId == department.id)
            .fold(0, (total, rate) => total + rate.price),
        3500,
      );
    }
    expect(rates.map((rate) => rate.price).toSet(), {1166, 1167});
  });

  test('does not split across mixed global and branch departments', () {
    expect(
      () => distributeSetPrice(
        amount: 3500,
        typeIds: [1],
        departments: const [
          Department(1, 'Тикув', branchId: 1),
          Department(2, 'Упаковка'),
        ],
        selectedBranchId: 0,
        departmentsNeedBranch: 'branch required',
        noPriceTargets: 'targets required',
      ),
      throwsA(
        isA<ApiException>().having(
          (error) => error.detail,
          'detail',
          'branch required',
        ),
      ),
    );
  });
}
