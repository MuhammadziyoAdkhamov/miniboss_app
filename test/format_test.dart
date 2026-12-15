import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:miniboss/core/api/api_error.dart';
import 'package:miniboss/core/format/kg.dart';
import 'package:miniboss/core/format/money.dart';
import 'package:miniboss/core/format/phone.dart';

void main() {
  test('Pul formati', () {
    expect(groupDigits(1250000), '1 250 000');
    expect(groupDigits(-5000), '-5 000');
    expect(formatSum(300), "300 so'm");
    expect(formatUsd('1250.5'), '\$1 250,50');
    expect(formatMoney('10', 'USD'), '\$10,00');
  });

  test('kg formati', () {
    expect(formatKg('12.500'), '12,5 kg');
    expect(formatKg('1200.000'), '1 200 kg');
    expect(parseDecimal('12,5').toString(), '12.5');
    expect(parseDecimal(''), isNull);
  });

  test('Telefon formati', () {
    expect(formatPhone('998900000001'), '+998 90 000 00 01');
    expect(formatPhone('900000001'), '+998 90 000 00 01');
    expect(formatPhone('123'), '123');
  });

  test('Server xatosi maydonlarga ajraladi', () {
    final e = DioException(
      requestOptions: RequestOptions(path: '/x'),
      type: DioExceptionType.badResponse,
      response: Response(
        requestOptions: RequestOptions(path: '/x'),
        statusCode: 422,
        data: {
          'error': {
            'code': 'VALIDATION',
            'message': 'Xato',
            'details': {
              'fields': [
                {'field': 'kg', 'message': 'Qoldiqdan ko\'p'},
              ],
            },
          },
        },
      ),
    );
    final f = ApiFailure.from(e);
    expect(f.kind, FailureKind.validation);
    expect(f.fieldErrors['kg'], 'Qoldiqdan ko\'p');
    expect(
      ApiFailure.from(
        DioException(
          requestOptions: RequestOptions(path: '/x'),
          type: DioExceptionType.connectionError,
        ),
      ).kind,
      FailureKind.network,
    );
  });
}
