import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/format/phone_input.dart';

TextEditingValue _type(String text) => const UzPhoneFormatter()
    .formatEditUpdate(
      TextEditingValue.empty,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );

void main() {
  test('Raqam +998 90 123 45 67 ko\'rinishida bo\'linadi', () {
    expect(_type('+998 901234567').text, '+998 90 123 45 67');
    expect(_type('901234567').text, '+998 90 123 45 67');
    expect(_type('+998 9012').text, '+998 90 12');
    expect(_type('+998 90123456789').text, '+998 90 123 45 67');
    expect(_type('').text, '+998 ');
  });

  test('Serverga +998901234567 bo\'lib ketadi', () {
    expect(phoneForApi('+998 90 123 45 67'), '+998901234567');
    expect(isPhoneComplete('+998 90 123 45 67'), isTrue);
    expect(isPhoneComplete('+998 90 12'), isFalse);
  });
}
