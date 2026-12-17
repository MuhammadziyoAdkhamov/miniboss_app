import 'package:flutter/material.dart';

import '../../theme/tokens.dart';
import '../format/date.dart';
import 'search_row.dart';

/// Davr matni: bitta kun bo'lsa faqat o'sha kun.
/// [short] — tor joy uchun: "05.12", "01–16.12", "28.11–05.12".
String rangeText(DateTimeRange r, {bool short = false}) {
  final s = r.start;
  final e = r.end;
  final thisYear = s.year == today().year && e.year == s.year;
  String dm(DateTime d) => formatDate(d).substring(0, 5);
  if (DateUtils.isSameDay(s, e)) {
    return short && thisYear ? dm(s) : formatDate(s);
  }
  if (short && thisYear) {
    final from = s.month == e.month ? dm(s).substring(0, 2) : dm(s);
    return '$from–${dm(e)}';
  }
  return '${formatDate(s)} – ${formatDate(e)}';
}

/// Sana tanlash: kalendardan bitta kun. Bir necha kun kerak bo'lsa pastdagi
/// tugma oraliq tanlashni ochadi. Bekor qilinsa `null`.
Future<DateTimeRange?> pickDayOrRange(
  BuildContext context,
  DateTimeRange? current,
) async {
  final t = today();
  final first = DateTime(2020);
  // `day: null` — "Bir necha kun" bosildi.
  final picked = await showModalBottomSheet<({DateTime? day})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) =>
        _DaySheet(initial: current?.end ?? t, first: first, last: t),
  );
  if (picked == null) return null;
  final day = picked.day;
  if (day != null) return DateTimeRange(start: day, end: day);
  if (!context.mounted) return null;
  return showDateRangePicker(
    context: context,
    firstDate: first,
    lastDate: t,
    initialDateRange: current ?? DateTimeRange(start: t, end: t),
  );
}

class _DaySheet extends StatefulWidget {
  const _DaySheet({
    required this.initial,
    required this.first,
    required this.last,
  });

  final DateTime initial;
  final DateTime first;
  final DateTime last;

  @override
  State<_DaySheet> createState() => _DaySheetState();
}

class _DaySheetState extends State<_DaySheet> {
  late DateTime _day = widget.initial;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        0,
        AppSpace.lg,
        AppSpace.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Kunni tanlang',
            style: TextStyle(
              fontSize: AppFont.headline,
              fontWeight: FontWeight.w800,
            ),
          ),
          CalendarDatePicker(
            initialDate: widget.initial,
            firstDate: widget.first,
            lastDate: widget.last,
            onDateChanged: (d) => setState(() => _day = d),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () => Navigator.pop(context, (day: _day)),
            child: Text('${_day.day}-${monthName(_day.month)}ni ko\'rsatish'),
          ),
          const SizedBox(height: AppSpace.sm),
          TextButton(
            style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
            onPressed: () => Navigator.pop(context, (day: null)),
            child: const Text('Bir necha kunni tanlash'),
          ),
        ],
      ),
    ),
  );
}

/// Sana filtri: bosilsa kun (yoki oraliq) tanlanadi, tanlangan bo'lsa
/// bosilganda tozalanadi.
FilterOption dateRangeOption(
  BuildContext context,
  DateTimeRange? range,
  ValueChanged<DateTimeRange?> onChanged,
) {
  if (range != null) {
    return FilterOption(
      '${rangeText(range)}  ✕',
      true,
      () => onChanged(null),
      toggle: true,
    );
  }
  return FilterOption('Sana', false, toggle: true, () async {
    final picked = await pickDayOrRange(context, null);
    if (picked != null) onChanged(picked);
  });
}

/// `from` / `to` so'rov parametrlari.
Map<String, Object?> rangeParams(DateTimeRange? r) => {
  'from': r == null ? null : apiDate(r.start),
  'to': r == null ? null : apiDate(r.end),
};
