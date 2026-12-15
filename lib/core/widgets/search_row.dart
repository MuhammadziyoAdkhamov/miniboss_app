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
  const FilterOption(this.label, this.selected, this.onTap);

  final String label;
  final bool selected;
  final VoidCallback onTap;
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
                prefixIcon: const Icon(Icons.search),
                isDense: true,
              ),
            ),
          if (widget.chips.isNotEmpty)
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                children: [
                  for (final c in widget.chips)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c.label),
                        selected: c.selected,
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

