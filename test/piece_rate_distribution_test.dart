import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/network/api_exception.dart';
import 'package:miniboss/features/catalog/data/piece_rate_repository.dart';
import 'package:miniboss/features/ish_yozish/domain/work_models.dart';

void main() {
  test('set price is distributed exactly for each branch', () {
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

    for (final branchId in [1, 2]) {
      final departmentIds = departments
          .where((department) => department.branchId == branchId)
          .map((department) => department.id)
          .toSet();
      expect(
        rates
            .where((rate) => departmentIds.contains(rate.departmentId))
            .fold(0, (total, rate) => total + rate.price),
        3500,
      );
    }

    final prices = rates.map((rate) => rate.price).toSet();
    expect(prices, {583, 584});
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
