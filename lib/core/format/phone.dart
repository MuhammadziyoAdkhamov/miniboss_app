/// O'zbek telefon raqamini ko'rsatish uchun: "998900000001" → "+998 90 000 00 01".
/// Tanilmagan ko'rinishdagi raqam o'zgarishsiz qaytadi.
String formatPhone(String? raw) {
  if (raw == null || raw.isEmpty) return '';
  var digits = raw.replaceAll(RegExp(r'\D'), '');
  if (digits.length == 9) digits = '998$digits';
  if (digits.length != 12 || !digits.startsWith('998')) return raw;
  final n = digits.substring(3);
  return '+998 ${n.substring(0, 2)} ${n.substring(2, 5)} '
      '${n.substring(5, 7)} ${n.substring(7)}';
}
