import 'package:decimal/decimal.dart';

import 'money.dart';

/// Server kg ni 3 xonali satr qilib beradi (`"12.500"`).
/// Ko'rsatish: "12,5 kg", "1 200 kg", "0,125 kg".
String formatKg(Object value) => '${formatDecimal(value)} kg';

/// Kasr sonni o'zbekcha ko'rinishda: ortiqcha nollarsiz, vergul bilan.
String formatDecimal(Object value) {
  final d = value is Decimal ? value : Decimal.parse(value.toString());
  final negative = d < Decimal.zero;
  var text = d.abs().toString();
  var frac = '';
  final dot = text.indexOf('.');
  if (dot >= 0) {
    frac = text.substring(dot + 1).replaceFirst(RegExp(r'0+$'), '');
    text = text.substring(0, dot);
  }
  final whole = groupDigits(int.parse(text));
  final out = frac.isEmpty ? whole : '$whole,$frac';
  return negative ? '-$out' : out;
}

/// Foydalanuvchi kiritgan sonni (vergul yoki nuqta bilan) [Decimal] ga.
/// Noto'g'ri bo'lsa `null`.
Decimal? parseDecimal(String input) {
  final cleaned = input.replaceAll(' ', '').replaceAll(',', '.');
  if (cleaned.isEmpty) return null;
  return Decimal.tryParse(cleaned);
}
