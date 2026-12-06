import 'package:decimal/decimal.dart';

/// "1140000.00" → "1 140 000"; "340.000" → "340"; "12.5" → "12.5".
String fmtNum(Object? v, {String sep = ' '}) {
  if (v == null) return '';
  final d = v is Decimal ? v : Decimal.tryParse(v.toString());
  if (d == null) return v.toString();
  final s = d.toString();
  final neg = s.startsWith('-');
  final parts = (neg ? s.substring(1) : s).split('.');
  final grouped = parts[0].replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => sep,
  );
  return '${neg ? '-' : ''}$grouped${parts.length > 1 ? '.${parts[1]}' : ''}';
}

Decimal dec(Object? v) =>
    v is Decimal ? v : (Decimal.tryParse(v?.toString() ?? '') ?? Decimal.zero);

/// Sana API uchun: 2026-12-02 (Toshkent kalendar kuni, vaqt zonasiga o'girilmaydi).
String apiDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseDay(String s) => DateTime.parse(s);

/// Server vaqti (UTC yoki +05:00) → Toshkent devor soati (telefon zonasidan
/// qat'i nazar). Zonasiz matn o'zgarishsiz qoladi.
DateTime parseUtc(String s) {
  final d = DateTime.parse(s);
  if (!d.isUtc) return d;
  final t = d.add(const Duration(hours: 5));
  return DateTime(t.year, t.month, t.day, t.hour, t.minute, t.second);
}

/// Toshkent hozirgi kuni (UTC+5, yoz/qish vaqti yo'q).
DateTime tashkentToday() {
  final n = DateTime.now().toUtc().add(const Duration(hours: 5));
  return DateTime(n.year, n.month, n.day);
}
