import 'package:flutter/widgets.dart';

import '../widgets/ui.dart';

const _months = [
  'январь',
  'февраль',
  'март',
  'апрель',
  'май',
  'июнь',
  'июль',
  'август',
  'сентябрь',
  'октябрь',
  'ноябрь',
  'декабрь',
];
const _weekdays = [
  'Душанба',
  'Сешанба',
  'Чоршанба',
  'Пайшанба',
  'Жума',
  'Шанба',
  'Якшанба',
];

String monthName(BuildContext c, int month) => c.tr(_months[month - 1]);

/// Hafta kuni nomi: "Шанба" / "Shanba".
String weekdayName(BuildContext c, DateTime d) =>
    c.tr(_weekdays[d.weekday - 1]);

/// To'liq sana, yili va hafta kuni bilan: "12-dekabr 2026, shanba".
String fullDate(BuildContext c, DateTime d) =>
    '${d.day}-${monthName(c, d.month)} ${d.year}, '
    '${weekdayName(c, d).toLowerCase()}';

/// "Душанба, 30-ноябрь"
String dayHeading(BuildContext c, DateTime d) =>
    '${c.tr(_weekdays[d.weekday - 1])}, ${d.day}-${monthName(c, d.month)}';

/// "16–30 ноябрь"
/// Aniq oraliq, yili bilan: "2 dekabr 2026" (bir kun), "1–15 dekabr 2026",
/// "16 dekabr 2026 – 15 yanvar 2027".
String rangeLabel(BuildContext c, DateTime from, DateTime to) {
  String day(DateTime d) => '${d.day} ${monthName(c, d.month)} ${d.year}';
  if (from.year == to.year && from.month == to.month) {
    return from.day == to.day
        ? day(from)
        : '${from.day}–${to.day} ${monthName(c, to.month)} ${to.year}';
  }
  return '${day(from)} – ${day(to)}';
}

/// "30.11.2026"
String shortDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
