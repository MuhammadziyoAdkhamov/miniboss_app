import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/data/demo/demo_store.dart';
import 'package:miniboss/features/xarajat/data/expense_repository.dart';
import 'package:miniboss/features/xarajat/domain/expense_models.dart';

void main() {
  test('bozorlik: yozish, jami, bos bekor qiladi — jamidan chiqadi', () async {
    final repo = DemoExpenseRepository((store: DemoStore(), notify: () {}));
    await repo.add(name: 'Ип', amount: Decimal.parse('45000'));
    await repo.add(
      name: 'Тугма',
      amount: Decimal.parse('12000'),
      note: '2 қути',
    );
    var list = await repo.list(ExpensePeriod.day);
    expect(list.length, 2);
    expect(expenseTotal(list), Decimal.parse('57000'));

    await repo.cancel(list.firstWhere((e) => e.name == 'Ип').id, 'хато');
    list = await repo.list(ExpensePeriod.day);
    expect(list.length, 2);
    expect(expenseTotal(list), Decimal.parse('12000'));
  });
}
