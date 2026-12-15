import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';

/// Qidiruv maydoni va filtr chiplari.
class SearchBarRow extends StatefulWidget {
  const SearchBarRow({
    super.key,
    this.onChanged,
    this.chips = const [],
    this.hint,
  });

  final ValueChanged<String>? onChanged;
  final List<FilterOption> chips;
  final String? hint;

  @override
  State<SearchBarRow> createState() => _SearchBarRowState();
}

class FilterOption {
  const FilterOption(
    this.label,
    this.selected,
    this.onTap, {
    this.toggle = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  /// Alohida yoqib-o'chiriladigan filtr (masalan, sana). Qolganlari bir-birini
  /// almashtiradi va iOS segment tugmasida chiqadi.
  final bool toggle;
}

class _SearchBarRowState extends State<SearchBarRow> {
  final _ctrl = TextEditingController();
  DateTime _last = DateTime(0);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _changed(String v) {
    final stamp = DateTime.now();
    _last = stamp;
    Future<void>.delayed(const Duration(milliseconds: 400), () {
      if (mounted && _last == stamp) widget.onChanged?.call(v.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final all = widget.chips;
    final segCount = all.where((c) => !c.toggle).length;
    // 2–4 ta bir-birini almashtiruvchi filtr — iOS segment tugmasi.
    final useSeg = segCount >= 2 && segCount <= 4;
    final segments = useSeg
        ? [
            for (final c in all)
              if (!c.toggle) c,
          ]
        : <FilterOption>[];
    final chips = useSeg
        ? [
            for (final c in all)
              if (c.toggle) c,
          ]
        : all;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.onChanged != null)
            TextField(
              controller: _ctrl,
              onChanged: _changed,
              style: const TextStyle(fontSize: 17),
              decoration: InputDecoration(
                hintText: widget.hint ?? l.commonSearch,
                prefixIcon: const Icon(CupertinoIcons.search),
                isDense: true,
              ),
            ),
          if (segments.length >= 2)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<int>(
                  groupValue: segments.indexWhere((c) => c.selected) < 0
                      ? null
                      : segments.indexWhere((c) => c.selected),
                  padding: const EdgeInsets.all(3),
                  onValueChanged: (i) {
                    if (i != null) segments[i].onTap();
                  },
                  children: {
                    for (var i = 0; i < segments.length; i++)
                      i: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          segments[i].label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: segments[i].selected
                                ? FontWeight.w600
                                : FontWeight.w500,
                          ),
                        ),
                      ),
                  },
                ),
              ),
            ),
          if (chips.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  for (final c in chips)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c.label),
                        selected: c.selected,
                        showCheckmark: false,
                        onSelected: (_) => c.onTap(),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
