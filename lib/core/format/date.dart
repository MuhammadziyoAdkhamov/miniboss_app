import 'package:intl/intl.dart';

final _display = DateFormat('dd.MM.yyyy');
final _displayTime = DateFormat('dd.MM.yyyy HH:mm');
final _api = DateFormat('yyyy-MM-dd');
final _month = DateFormat('yyyy-MM');

/// Ekranda: 15.12.2026.
String formatDate(DateTime d) => _display.format(d);

/// Ekranda vaqt bilan: 15.12.2026 09:30.
String formatDateTime(DateTime d) => _displayTime.format(d.toLocal());

/// API uchun sana: 2026-12-15.
String apiDate(DateTime d) => _api.format(d);

/// API uchun oy: 2026-12.
String apiMonth(DateTime d) => _month.format(d);

/// API sanasini o'qiydi (`2026-12-15` yoki ISO vaqt).
DateTime? parseApiDate(String? s) => s == null ? null : DateTime.tryParse(s);

/// Bugungi sana (vaqtsiz).
DateTime today() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day);
}

const _months = [
  'yanvar',
  'fevral',
  'mart',
  'aprel',
  'may',
  'iyun',
  'iyul',
  'avgust',
  'sentabr',
  'oktabr',
  'noyabr',
  'dekabr',
];
const _weekdays = [
  'Dushanba',
  'Seshanba',
  'Chorshanba',
  'Payshanba',
  'Juma',
  'Shanba',
  'Yakshanba',
];

/// Oy nomi: "dekabr".
String monthName(int month) => _months[month - 1];

/// Oy va yil: "Dekabr 2026".
String monthYear(DateTime d) {
  final m = monthName(d.month);
  return '${m[0].toUpperCase()}${m.substring(1)} ${d.year}';
}

/// Sarlavha: "Dushanba, 15-dekabr".
String dayHeading(DateTime d) =>
    '${_weekdays[d.weekday - 1]}, ${d.day}-${monthName(d.month)}';
