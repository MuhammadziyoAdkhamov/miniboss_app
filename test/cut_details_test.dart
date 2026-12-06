import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/features/ish_yozish/domain/work_models.dart';

void main() {
  test('bichuv tafsiloti: taxmin va faqat berilgan maydonlar yuboriladi', () {
    final c = CutDetails(layers: 25, perLayer: 20, kg: Decimal.parse('12.5'));
    expect(c.estimate, 500);
    expect(c.toApi(), {
      'qavat_soni': 25,
      'qavatdagi_dona': 20,
      'mato_kg': '12.5',
    });
    expect(const CutDetails().isEmpty, isTrue);
    expect(const CutDetails(layers: 3).estimate, isNull);
  });
}
