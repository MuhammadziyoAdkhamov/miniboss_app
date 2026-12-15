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
