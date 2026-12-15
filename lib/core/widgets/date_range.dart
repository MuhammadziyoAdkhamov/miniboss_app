import 'package:flutter/material.dart';

import '../format/date.dart';
import 'search_row.dart';

/// Sana oralig'i filtri: bosilsa tanlanadi, tanlangan bo'lsa bosilganda tozalanadi.
FilterOption dateRangeOption(
  BuildContext context,
  DateTimeRange? range,
  ValueChanged<DateTimeRange?> onChanged,
) {
  if (range != null) {
    final label = range.start == range.end
        ? formatDate(range.start)
        : '${formatDate(range.start)} – ${formatDate(range.end)}';
    return FilterOption('$label  ✕', true, () => onChanged(null), toggle: true);
  }
  return FilterOption('Sana', false, toggle: true, () async {
    final t = today();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: t,
      initialDateRange: DateTimeRange(start: t, end: t),
    );
    if (picked != null) onChanged(picked);
  });
}

/// `from` / `to` so'rov parametrlari.
Map<String, Object?> rangeParams(DateTimeRange? r) => {
  'from': r == null ? null : apiDate(r.start),
  'to': r == null ? null : apiDate(r.end),
};
