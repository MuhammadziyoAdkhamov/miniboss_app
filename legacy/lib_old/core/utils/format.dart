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

/// Foydalanuvchi yozgan summa/miqdor: "1 000,5", "1.000,5", "1,000.5",
/// "50 000", "50,000", "1000.5", "0,5". Bo'sh joy — doim minglik ajratgich.
/// Ikki xil ajratgich bo'lsa, oxirgisi — kasr. Bitta ajratgich bir necha
/// marta bo'lsa — minglik. Bitta ajratgich bir marta: undan keyin aniq 3 ta
/// raqam va oldida 1–3 raqam (0 emas) bo'lsa — minglik ("50,000" → 50000),
/// aks holda — kasr ("1000,5", "0,500", "12,5"). Noto'g'ri bo'lsa — null.
Decimal? parseMoney(String s) {
  // \s Dart'da (JS kabi) NBSP va ingichka bo'sh joylarni ham qamraydi.
  var t = s.replaceAll(RegExp(r'\s'), '');
  if (t.isEmpty) return null;
  if (!RegExp(r'^[0-9.,]+$').hasMatch(t)) return null;
  final lastDot = t.lastIndexOf('.');
  final lastComma = t.lastIndexOf(',');
  if (lastDot >= 0 && lastComma >= 0) {
    final dec = lastDot > lastComma ? '.' : ',';
    final group = dec == '.' ? ',' : '.';
    final i = t.lastIndexOf(dec);
    final intPart = t.substring(0, i);
    final frac = t.substring(i + 1);
    if (intPart.contains(dec) || frac.contains(group)) return null;
    if (!_grouped(intPart, group)) return null;
    t = '${intPart.replaceAll(group, '')}.$frac';
  } else if (lastDot >= 0 || lastComma >= 0) {
    final sep = lastDot >= 0 ? '.' : ',';
    final parts = t.split(sep);
    if (parts.length > 2) {
      if (!_grouped(t, sep)) return null;
      t = t.replaceAll(sep, '');
    } else {
      final head = parts[0];
      final tail = parts[1];
      final thousands =
          tail.length == 3 &&
          head.isNotEmpty &&
          head.length <= 3 &&
          head != '0';
      t = thousands ? '$head$tail' : '$head.$tail';
    }
  }
  if (t.startsWith('.')) t = '0$t';
  if (t.endsWith('.')) t = t.substring(0, t.length - 1);
  if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(t)) return null;
  return Decimal.tryParse(t);
}

/// Miqdor (kg, metr): bitta "," yoki "." bir marta kelsa — doim kasr
/// ("1,500" → 1.5 kg, 1500 emas). Qolgan holatlar — [parseMoney] kabi.
Decimal? parseQty(String s) {
  final t = s.replaceAll(RegExp(r'\s'), '');
  final seps = RegExp(r'[.,]').allMatches(t).length;
  if (seps == 1) {
    final n = t.replaceFirst(',', '.');
    final v = n.startsWith('.') ? '0$n' : n;
    if (!RegExp(r'^\d+(\.\d+)?$').hasMatch(v)) return null;
    return Decimal.tryParse(v);
  }
  return parseMoney(s);
}

/// "1.000.000" kabi: birinchi guruh 1–3 raqam, qolganlari aniq 3 raqam.
bool _grouped(String s, String sep) {
  if (!s.contains(sep)) return true;
  final g = s.split(sep);
  if (g.first.isEmpty || g.first.length > 3) return false;
  return g.skip(1).every((x) => x.length == 3);
}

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

/// Toshkent hozirgi vaqti (UTC+5).
DateTime tashkentNow() {
  final n = DateTime.now().toUtc().add(const Duration(hours: 5));
  return DateTime(n.year, n.month, n.day, n.hour, n.minute);
}

/// Toshkent hozirgi kuni (UTC+5, yoz/qish vaqti yo'q).
DateTime tashkentToday() {
  final n = DateTime.now().toUtc().add(const Duration(hours: 5));
  return DateTime(n.year, n.month, n.day);
}
