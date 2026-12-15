import 'package:decimal/decimal.dart';

/// Butun sonni uchtalab bo'sh joy bilan ajratadi: 1250000 → "1 250 000".
String groupDigits(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(' ');
    buf.write(digits[i]);
  }
  return negative ? '-$buf' : buf.toString();
}

/// So'm (butun son): 1250000 → "1 250 000 so'm".
String formatSum(int value) => "${groupDigits(value)} so'm";

/// Dollar (satr yoki [Decimal], 2 xona): "1250.5" → "$1 250,50".
String formatUsd(Object value) {
  final d = value is Decimal ? value : Decimal.parse(value.toString());
  final negative = d < Decimal.zero;
  final fixed = d.abs().toStringAsFixed(2);
  final parts = fixed.split('.');
  final whole = groupDigits(int.parse(parts[0]));
  return '${negative ? '-' : ''}\$$whole,${parts[1]}';
}

/// Valyuta kodiga qarab: `UZS` → so'm, `USD` → dollar.
String formatMoney(Object value, String currency) {
  if (currency.toUpperCase() == 'USD') return formatUsd(value);
  final n = value is int
      ? value
      : Decimal.parse(value.toString()).toBigInt().toInt();
  return formatSum(n);
}
