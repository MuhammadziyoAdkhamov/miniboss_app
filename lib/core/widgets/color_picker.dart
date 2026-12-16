/// Rang tanlash: rangli dumaloqlar + nomini yozish (masalan "q" → Qizil, Qora).
library;

import 'package:flutter/material.dart';

import 'fields.dart';

/// Rang nomi → rang (eng ko'p ishlatiladiganlari).
const kColorSwatches = <String, Color>{
  "Ko'k": Color(0xFF2F6FDB),
  "To'q ko'k": Color(0xFF1C3A7A),
  'Qizil': Color(0xFFE5393B),
  'Qora': Color(0xFF1C1C1E),
  'Oq': Color(0xFFF2F2F2),
  'Kulrang': Color(0xFF8E8E93),
  'Yashil': Color(0xFF2EA44F),
  'Sariq': Color(0xFFF2C230),
  'Pushti': Color(0xFFF06292),
  'Binafsha': Color(0xFF8E44AD),
  'Jigarrang': Color(0xFF8D6E63),
  'Bej': Color(0xFFD7C4A3),
};

String _norm(String s) =>
    s.trim().toLowerCase().replaceAll(RegExp("['’ʻʼ`]"), '');

/// Nomi bo'yicha aniq mos keladigan ro'yxatdagi rang, topilmasa `null`.
Color? swatchFor(String name) {
  final n = _norm(name);
  if (n.isEmpty) return null;
  for (final e in kColorSwatches.entries) {
    if (_norm(e.key) == n) return e.value;
  }
  return null;
}

/// Ro'yxatda bo'lmagan nom uchun ham doimiy (nomga bog'liq) rang beradi.
Color colorFor(String name) =>
    swatchFor(name) ??
    Color(0xFF000000 | (name.hashCode & 0x7F7F7F) | 0x404040);

/// Rang ustidagi yozuv uchun o'qiladigan rang.
Color onColorFor(Color c) =>
    c.computeLuminance() > 0.6 ? Colors.black87 : Colors.white;

/// Rangli dumaloq (oq rang ham ko'rinishi uchun ingichka chiziq bilan).
class ColorDot extends StatelessWidget {
  const ColorDot({
    super.key,
    required this.color,
    this.size = 28,
    this.selected = false,
  });

  final Color color;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 3 : 1,
        ),
      ),
      child: selected
          ? Icon(Icons.check, size: size * 0.55, color: onColorFor(color))
          : null,
    );
  }
}

/// Rang maydoni: nomini yozish yoki pastdagi rangli dumaloqdan tanlash.
///
/// Yozganda mos rangli dumaloqlar qoladi ("q" → Qizil va Qora). Ro'yxatda
/// bo'lmagan rangni ham yozish mumkin. Qiymat [controller] da.
class ColorPickerField extends StatefulWidget {
  const ColorPickerField({
    super.key,
    required this.controller,
    this.label = 'Rang',
    this.serverError,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? serverError;
  final ValueChanged<String>? onChanged;

  @override
  State<ColorPickerField> createState() => _ColorPickerFieldState();
}

class _ColorPickerFieldState extends State<ColorPickerField> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
  }

  @override
  void didUpdateWidget(ColorPickerField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_rebuild);
      widget.controller.addListener(_rebuild);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  void _pick(String name) {
    widget.controller.value = TextEditingValue(
      text: name,
      selection: TextSelection.collapsed(offset: name.length),
    );
    widget.onChanged?.call(name);
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    final typed = _norm(text);
    final exact = swatchFor(text);
    final shown = [
      for (final e in kColorSwatches.entries)
        if (typed.isEmpty || exact != null || _norm(e.key).contains(typed)) e,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: widget.controller,
          label: widget.label,
          serverError: widget.serverError,
          onChanged: widget.onChanged,
          suffix: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ColorDot(color: exact ?? Colors.transparent, size: 26),
          ),
        ),
        if (shown.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Wrap(
              spacing: 10,
              runSpacing: 8,
              children: [
                for (final e in shown)
                  Semantics(
                    button: true,
                    label: e.key,
                    child: InkResponse(
                      radius: 32,
                      onTap: () => _pick(e.key),
                      child: SizedBox(
                        width: 64,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ColorDot(
                              color: e.value,
                              size: 40,
                              selected:
                                  exact == e.value && _norm(e.key) == typed,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              e.key,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
