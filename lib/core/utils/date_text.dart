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

/// "Душанба, 30-ноябрь"
String dayHeading(BuildContext c, DateTime d) =>
    '${c.tr(_weekdays[d.weekday - 1])}, ${d.day}-${monthName(c, d.month)}';

/// "16–30 ноябрь"
String rangeLabel(BuildContext c, DateTime from, DateTime to) =>
    from.month == to.month
    ? '${from.day}–${to.day} ${monthName(c, to.month)}'
    : '${from.day} ${monthName(c, from.month)} – ${to.day} ${monthName(c, to.month)}';

/// "30.11.2026"
String shortDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}';
