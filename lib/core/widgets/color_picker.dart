/// Rang tanlash: rangli dumaloqlar + nomini yozish (masalan "q" → Qizil, Qora).
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../api/api_error.dart';
import '../shared/shared_docs.dart';
import 'dialogs.dart';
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

/// Yangi rang qo'shganda tanlanadigan tuslar (och-to'qlari yonma-yon).
const kShades = <Color>[
  Color(0xFFF2F2F2),
  Color(0xFFD7C4A3),
  Color(0xFFBF8F65),
  Color(0xFF8D6E63),
  Color(0xFF4E342E),
  Color(0xFF1C1C1E),
  Color(0xFFFFF176),
  Color(0xFFF2C230),
  Color(0xFFF57C00),
  Color(0xFFE5393B),
  Color(0xFF8B1E2D),
  Color(0xFF48484A),
  Color(0xFFF8BBD0),
  Color(0xFFF06292),
  Color(0xFFC9A7E0),
  Color(0xFF8E44AD),
  Color(0xFF7A7A3A),
  Color(0xFF8E8E93),
  Color(0xFF7EC8F2),
  Color(0xFF2F6FDB),
  Color(0xFF1C3A7A),
  Color(0xFF1ABC9C),
  Color(0xFF2EA44F),
  Color(0xFF1B5E20),
];

String _norm(String s) =>
    s.trim().toLowerCase().replaceAll(RegExp("['’ʻʼ`]"), '');

/// Boshlang'ich namunalar (mijoz so'rovi 16.12). Qolganini foydalanuvchi
/// o'zi qo'shadi; [kColorSwatches] nomga mos dumaloq rangi uchun.
const kSuggestedColors = ["Ko'k", 'Oq', 'Pushti'];

/// Tanlash oynasidagi ranglar ro'yxati va tuslari: serverda umumiy, telefonda
/// nusxasi (kirishdan oldin va internetsiz shu ko'rinadi).
class ColorPalette extends ValueNotifier<List<String>> {
  ColorPalette._() : super(kSuggestedColors);

  static final instance = ColorPalette._();
  static const _storage = FlutterSecureStorage();
  static const _key = 'color_palette';
  static const _shadesKey = 'color_shades';

  /// Foydalanuvchi o'zi tanlagan tus: nom ([_norm]) → rang.
  final Map<String, Color> _shades = {};

  Color? shadeOf(String name) => _shades[_norm(name)];

  static final _doc = docRef('color_palette');
  SharedDocs? _remote;

  /// Kirgandan keyin chaqiriladi: serverdagi ro'yxat olinadi, u yerda hali
  /// bo'lmasa telefondagisi ko'chiriladi.
  Future<void> attach(SharedDocs docs) async {
    _remote = docs;
    await load();
    await _pull();
  }

  Future<void> _pull() async {
    try {
      final data = await _remote?.load(_doc, legacy: () async => _json());
      if (data is! Map) return;
      _shades
        ..clear()
        ..addAll({
          for (final e in ((data['shades'] as Map?) ?? const {}).entries)
            e.key as String: Color((e.value as num).toInt()),
        });
      value = List.unmodifiable((data['colors'] as List).cast<String>());
      notifyListeners();
      await _persist();
    } on Object catch (e) {
      debugPrint("Ranglar serverdan o'qilmadi: $e");
    }
  }

  Map<String, Object> _json() => {
    'colors': [...value],
    'shades': {for (final e in _shades.entries) e.key: e.value.toARGB32()},
  };

  /// [change] ni serverdagi oxirgi ro'yxatga qo'llaydi, shunda boshqa
  /// telefonda qo'shilgan rang yo'qolmaydi.
  Future<void> _edit(void Function() change) async {
    await load();
    change();
    notifyListeners();
    await _persist();
    final docs = _remote;
    if (docs == null) return;
    for (var attempt = 0; attempt < 2; attempt++) {
      try {
        await docs.save(_doc, _json());
        return;
      } on ApiFailure catch (e) {
        if (e.code != 'VERSION_CONFLICT') {
          debugPrint('Ranglar serverga yozilmadi: $e');
          return;
        }
        await _pull();
        change();
        notifyListeners();
        await _persist();
      }
    }
  }

  Future<void> _persist() async {
    try {
      await _storage.write(key: _key, value: jsonEncode(value));
      await _storage.write(
        key: _shadesKey,
        value: jsonEncode(_json()['shades']),
      );
    } on Object catch (e) {
      debugPrint("Ranglar ro'yxati saqlanmadi: $e");
    }
  }

  Future<void>? _loading;

  Future<void> load() => _loading ??= _read();

  Future<void> _read() async {
    try {
      final shades = await _storage.read(key: _shadesKey);
      if (shades != null) {
        for (final e in (jsonDecode(shades) as Map).entries) {
          _shades[e.key as String] = Color(e.value as int);
        }
      }
      final raw = await _storage.read(key: _key);
      if (raw != null) value = (jsonDecode(raw) as List).cast<String>();
    } on Object catch (e) {
      debugPrint("Ranglar ro'yxati o'qilmadi: $e");
    }
  }

  void _set(List<String> list) => value = List.unmodifiable(list);

  Future<void> setShade(String name, Color shade) =>
      _edit(() => _shades[_norm(name)] = shade);

  static bool _same(String a, String b) => _norm(a) == _norm(b);

  Future<void> add(Iterable<String> names) async {
    await load();
    // Yangi nom bo'lmasa serverga bekorga yozilmaydi.
    if (splitColors([...value, ...names].join(',')).length == value.length) {
      return;
    }
    await _edit(() => _set(splitColors([...value, ...names].join(','))));
  }

  Future<void> rename(String from, String to) => _edit(() {
    final next = [for (final c in value) _same(c, from) ? to : c];
    if (!next.any((c) => _same(c, to))) next.add(to);
    _set(splitColors(next.join(',')));
  });

  Future<void> remove(String name) => _edit(
    () => _set([
      for (final c in value)
        if (!_same(c, name)) c,
    ]),
  );
}

/// Foydalanuvchi tanlagan tus yoki nomga mos rang ("Och jigarrang" ham
/// jigarrang), topilmasa `null`.
Color? swatchFor(String name) {
  final n = _norm(name);
  if (n.isEmpty) return null;
  final own = ColorPalette.instance.shadeOf(name);
  if (own != null) return own;
  for (final e in kColorSwatches.entries) {
    if (_norm(e.key) == n) return e.value;
  }
  for (final e in kColorSwatches.entries) {
    if (n.endsWith(' ${_norm(e.key)}')) return e.value;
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
    this.required = false,
    this.serverError,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final bool required;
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
    ColorPalette.instance
      ..addListener(_rebuild)
      ..load();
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
    ColorPalette.instance.removeListener(_rebuild);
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
      for (final c in ColorPalette.instance.value)
        if (typed.isEmpty || exact != null || _norm(c).contains(typed)) c,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: widget.controller,
          label: widget.label,
          required: widget.required,
          serverError: widget.serverError,
          onChanged: widget.onChanged,
          suffix: Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ColorDot(color: exact ?? Colors.transparent, size: 26),
          ),
        ),
        // Yangi rang faqat to'liq nom yozilganda qo'shiladi: "T" yozilayotgan
        // paytda tus bosilib, "T" degan rang paydo bo'lmasin.
        if (typed.length >= 3 &&
            !shown.any((c) => _norm(c).contains(typed)) &&
            !ColorPalette.instance.value.any((c) => _norm(c) == typed))
          _ShadeGrid(
            selected: exact,
            onPick: (c) async {
              await ColorPalette.instance.setShade(text, c);
              await ColorPalette.instance.add([text]);
            },
          ),
        if (shown.isNotEmpty)
          _ColorGrid(
            names: shown,
            isSelected: (c) => _norm(c) == typed,
            onTap: _pick,
            onRenamed: (from, to) {
              if (_norm(from) == typed) _pick(to);
            },
            onDeleted: (c) {
              if (_norm(c) == typed) _pick('');
            },
          ),
      ],
    );
  }
}

/// "Qora, Oq" → [Qora, Oq]. Bo'sh, takror va 1 harfli ("T" — yozib
/// tugatilmagan) nomlar tashlanadi.
List<String> splitColors(String? text) {
  final seen = <String>{};
  return [
    for (final part in (text ?? '').split(','))
      if (_norm(part).length >= 2 && seen.add(_norm(part))) part.trim(),
  ];
}

/// Bir nechta rang tanlash (ixtiyoriy): dumaloqni bosish qo'shadi, yana
/// bosish olib tashlaydi. Ro'yxatda yo'q rang yozib qo'shiladi.
///
/// Qiymat [controller] da "Qora, Oq" ko'rinishida turadi, chunki serverda
/// model rangi bitta matn ([maxLength] belgigacha). Rangsiz — bo'sh matn.
class MultiColorPickerField extends StatefulWidget {
  const MultiColorPickerField({
    super.key,
    required this.controller,
    this.serverError,
    this.maxLength = 50,
  });

  final TextEditingController controller;
  final String? serverError;
  final int maxLength;

  @override
  State<MultiColorPickerField> createState() => _MultiColorPickerFieldState();
}

class _MultiColorPickerFieldState extends State<MultiColorPickerField> {
  late List<String> _selected = splitColors(widget.controller.text);
  final _input = TextEditingController();

  /// Yozilayotgan yangi rang uchun tanlangan tus.
  Color? _shade;

  /// Modelda bor, lekin ro'yxatda yo'q ranglar: olib tashlansa ham oyna
  /// yopilguncha ko'rinib turadi.
  late List<String> _extra = [..._selected];

  @override
  void initState() {
    super.initState();
    ColorPalette.instance
      ..addListener(_rebuild)
      ..load();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    ColorPalette.instance.removeListener(_rebuild);
    final pending = splitColors(_input.text);
    final shade = _shade;
    if (pending.isNotEmpty) {
      scheduleMicrotask(() => _store(pending, shade));
    }
    _input.dispose();
    super.dispose();
  }

  static Future<void> _store(List<String> names, Color? shade) async {
    if (shade != null && names.length == 1) {
      await ColorPalette.instance.setShade(names.single, shade);
    }
    await ColorPalette.instance.add(names);
  }

  /// Yozilib, hali "+" bosilmagan rang ham saqlanadi.
  void _sync() {
    widget.controller.text = splitColors([..._selected, _input.text].join(','))
        .join(', ');
  }

  bool _has(String name) => _selected.any((c) => _norm(c) == _norm(name));

  void _toggle(String name) => setState(() {
    if (_has(name)) {
      _selected.removeWhere((c) => _norm(c) == _norm(name));
    } else {
      _selected.add(name);
    }
    _input.clear();
    _shade = null;
    _sync();
  });

  void _addTyped() {
    final typed = splitColors(_input.text);
    if (typed.isEmpty) return;
    final shade = _shade;
    setState(() {
      _selected = splitColors([..._selected, ...typed].join(','));
      _input.clear();
      _shade = null;
      _sync();
    });
    _store(typed, shade);
  }

  /// [to] `null` — o'chirildi, aks holda nomi o'zgardi.
  void _replace(String from, String? to) => setState(() {
    List<String> change(List<String> list) => splitColors(
      [for (final c in list) _norm(c) == _norm(from) ? (to ?? '') : c]
          .join(','),
    );
    _selected = change(_selected);
    _extra = change(_extra);
    _sync();
  });

  String? get _tooLong => widget.controller.text.length > widget.maxLength
      ? "Ranglar ko'payib ketdi, bittasini olib tashlang"
      : null;

  @override
  Widget build(BuildContext context) {
    final typed = _norm(_input.text);
    final shown = [
      for (final c in splitColors(
        [...ColorPalette.instance.value, ..._extra].join(','),
      ))
        if (_norm(c).contains(typed)) c,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: _input,
          label: 'Boshqa rang yozish',
          serverError: widget.serverError,
          errorText: _tooLong,
          validator: (_) => _tooLong,
          textInputAction: TextInputAction.done,
          onChanged: (_) => setState(_sync),
          onSubmitted: (_) => _addTyped(),
          suffix: IconButton(
            tooltip: "Rang qo'shish",
            icon: const Icon(Icons.add_circle_outline),
            onPressed: _addTyped,
          ),
        ),
        // Tus faqat to'liq nom yozilgach ("T" emas).
        if (splitColors(_input.text).length == 1 &&
            _norm(_input.text).length >= 3)
          _ShadeGrid(
            selected: _shade ?? swatchFor(_input.text),
            onPick: (c) => setState(() => _shade = c),
          ),
        if (shown.isNotEmpty)
          _ColorGrid(
            names: shown,
            isSelected: _has,
            onTap: _toggle,
            onRenamed: _replace,
            onDeleted: (c) => _replace(c, null),
          ),
      ],
    );
  }
}

/// Formadagi ixcham rang qatori: tanlangan ranglar ko'rinadi, bosilganda
/// pastdan [MultiColorPickerField] oynasi chiqadi (forma cho'zilmaydi).
class MultiColorTile extends StatefulWidget {
  const MultiColorTile({
    super.key,
    required this.controller,
    this.label = 'Rang',
    this.serverError,
    this.maxLength = 50,
  });

  final TextEditingController controller;
  final String label;
  final String? serverError;
  final int maxLength;

  @override
  State<MultiColorTile> createState() => _MultiColorTileState();
}

class _MultiColorTileState extends State<MultiColorTile> {
  Future<void> _open(FormFieldState<void> field) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final before = widget.controller.text;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          4,
          20,
          20 +
              MediaQuery.viewPaddingOf(ctx).bottom +
              MediaQuery.viewInsetsOf(ctx).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MultiColorPickerField(
              controller: widget.controller,
              maxLength: widget.maxLength,
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tayyor'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
    if (widget.controller.text != before) field.didChange(null);
    field.validate();
  }

  @override
  Widget build(BuildContext context) {
    final colors = splitColors(widget.controller.text);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: FormField<void>(
        validator: (_) => widget.controller.text.length > widget.maxLength
            ? "Ranglar ko'payib ketdi, bittasini olib tashlang"
            : null,
        builder: (field) => InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => _open(field),
          child: InputDecorator(
            isEmpty: colors.isEmpty,
            decoration: InputDecoration(
              labelText: '${widget.label} (ixtiyoriy)',
              errorText: field.errorText ?? widget.serverError,
              errorMaxLines: 3,
              suffixIcon: const Icon(Icons.palette_outlined),
            ),
            child: colors.isEmpty
                ? const SizedBox(height: 28)
                : Row(
                    children: [
                      const SizedBox(height: 28),
                      for (final c in colors.take(4))
                        Padding(
                          padding: const EdgeInsets.only(right: 4),
                          child: ColorDot(color: colorFor(c), size: 20),
                        ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          colors.join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 18),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

/// Rangli dumaloqlar, ekran eniga teng bo'linadi. Bosib turilsa —
/// "Tahrirlash" va "O'chirish" ([ColorPalette] dagi ro'yxat o'zgaradi).
class _ColorGrid extends StatelessWidget {
  const _ColorGrid({
    required this.names,
    required this.isSelected,
    required this.onTap,
    required this.onRenamed,
    required this.onDeleted,
  });

  final List<String> names;
  final bool Function(String name) isSelected;
  final ValueChanged<String> onTap;
  final void Function(String from, String to) onRenamed;
  final ValueChanged<String> onDeleted;

  Future<void> _rename(BuildContext context, String name) async {
    var text = name;
    final before = colorFor(name);
    var shade = before;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Rangni tahrirlash'),
        content: SizedBox(
          width: 400,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  initialValue: name,
                  style: const TextStyle(fontSize: 18),
                  onChanged: (v) => text = v,
                  onFieldSubmitted: (_) => Navigator.pop(ctx, true),
                ),
                const SizedBox(height: 14),
                StatefulBuilder(
                  builder: (_, setShade) => _ShadeGrid(
                    selected: shade,
                    onPick: (c) => setShade(() => shade = c),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Bekor qilish'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Saqlash'),
          ),
        ],
      ),
    );
    final to = splitColors(text).firstOrNull;
    if (ok != true || to == null) return;
    // Nom o'zgarsa ham tus o'zi bilan qoladi.
    if (shade != before || (to != name && swatchFor(to) != shade)) {
      await ColorPalette.instance.setShade(to, shade);
    }
    if (to == name) return;
    if (context.mounted) onRenamed(name, to);
    await ColorPalette.instance.rename(name, to);
  }

  Future<void> _delete(BuildContext context, String name) async {
    if (!await confirmDelete(context, '"$name" rangi')) return;
    if (context.mounted) onDeleted(name);
    await ColorPalette.instance.remove(name);
  }

  void _actions(BuildContext context, String name) => showActionsSheet(
    context,
    title: name,
    actions: [
      LongPressAction(
        label: 'Tahrirlash',
        icon: Icons.edit_outlined,
        onTap: () => _rename(context, name),
      ),
      LongPressAction(
        label: "O'chirish",
        icon: Icons.delete_outline,
        destructive: true,
        onTap: () => _delete(context, name),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: LayoutBuilder(
        builder: (_, box) {
          final most = (box.maxWidth / 80).floor().clamp(3, 8);
          final columns = names.length.clamp(3, most);
          final cell = (box.maxWidth / columns).floorToDouble();
          return Wrap(
            runSpacing: 10,
            children: [
              for (final name in names)
                Semantics(
                  button: true,
                  selected: isSelected(name),
                  label: name,
                  child: InkResponse(
                    radius: 32,
                    onTap: () => onTap(name),
                    onLongPress: () => _actions(context, name),
                    child: SizedBox(
                      width: cell,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ColorDot(
                            color: colorFor(name),
                            size: 40,
                            selected: isSelected(name),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// "Tusini tanlang": yangi yoki tahrirlanayotgan rang uchun dumaloqlar.
class _ShadeGrid extends StatelessWidget {
  const _ShadeGrid({required this.selected, required this.onPick});

  final Color? selected;
  final ValueChanged<Color> onPick;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Tusini tanlang', style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 8),
        for (var i = 0; i < kShades.length; i += 6)
          Row(
            children: [
              for (final c in kShades.skip(i).take(6))
                Expanded(
                  child: InkResponse(
                    radius: 26,
                    onTap: () => onPick(c),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Center(
                        child: ColorDot(
                          color: c,
                          size: 36,
                          selected: c == selected,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    ),
  );
}
