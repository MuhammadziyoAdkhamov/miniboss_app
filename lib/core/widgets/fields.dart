import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/app_localizations.dart';
import '../format/date.dart';

/// Majburiy maydon belgisi bilan yorliq: "Nomi*".
String req(String label) => '$label*';

/// Bo'sh emasligini tekshiruvchi.
FormFieldValidator<String> requiredValidator(BuildContext context) {
  final msg = AppL10n.of(context).commonRequired;
  return (v) => (v == null || v.trim().isEmpty) ? msg : null;
}

/// Matn maydoni: server xatosi ([serverError]) maydon ostida chiqadi.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.required = false,
    this.serverError,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.helper,
    this.suffix,
    this.maxLines = 1,
    this.enabled = true,
    this.onChanged,
    this.obscure = false,
    this.autofocus = false,
    this.textInputAction,
    this.onSubmitted,
    this.errorText,
    this.hint,
    this.prefixIcon,
  });

  final TextEditingController controller;
  final String label;
  final bool required;
  final String? serverError;
  final String? hint;
  final IconData? prefixIcon;

  /// Mahalliy xato (masalan, qoldiqdan oshdi) — darhol ko'rinadi.
  final String? errorText;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? helper;
  final Widget? suffix;
  final int maxLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final bool obscure;
  final bool autofocus;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final reqV = required ? requiredValidator(context) : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        obscureText: obscure,
        autofocus: autofocus,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        maxLines: maxLines,
        textInputAction: textInputAction,
        onFieldSubmitted: onSubmitted,
        style: const TextStyle(fontSize: 18),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        onChanged: onChanged,
        validator: (v) => reqV?.call(v) ?? validator?.call(v),
        decoration: InputDecoration(
          labelText: required ? req(label) : label,
          helperText: helper,
          hintText: hint,
          prefixIcon: prefixIcon == null ? null : Icon(prefixIcon),
          errorText: errorText ?? serverError,
          errorMaxLines: 3,
          suffixIcon: suffix,
        ),
      ),
    );
  }
}

/// Butun son uchun formatter (faqat raqam).
final digitsOnly = FilteringTextInputFormatter.digitsOnly;

/// Kasr son (vergul yoki nuqta) formatter.
final decimalInput = FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'));

/// Butun sonni o'qiydi (bo'sh joylarsiz).
int? parseIntInput(String s) => int.tryParse(s.replaceAll(' ', ''));

/// Sana maydoni: bosilganda kalendar, standart — bugun.
class DateField extends StatelessWidget {
  const DateField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.required = true,
    this.serverError,
    this.enabled = true,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final bool required;
  final String? serverError;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: !enabled
            ? null
            : () async {
                final picked = await pickIosDate(context, value);
                if (picked != null) onChanged(picked);
              },
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: required ? req(label) : label,
            errorText: serverError,
            suffixIcon: const Icon(CupertinoIcons.calendar),
            enabled: enabled,
          ),
          child: Text(formatDate(value), style: const TextStyle(fontSize: 18)),
        ),
      ),
    );
  }
}

/// iOS sana barabani: pastdan chiqadi, "Tayyor" bilan tasdiqlanadi.
Future<DateTime?> pickIosDate(BuildContext context, DateTime initial) {
  var current = initial;
  final last = DateTime.now().add(const Duration(days: 366));
  return showCupertinoModalPopup<DateTime>(
    context: context,
    builder: (ctx) {
      final l = AppL10n.of(ctx);
      return Container(
        color: CupertinoColors.systemBackground.resolveFrom(ctx),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  CupertinoButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: Text(l.commonCancel),
                  ),
                  const Spacer(),
                  CupertinoButton(
                    onPressed: () => Navigator.pop(ctx, current),
                    child: Text(
                      l.commonSave,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 240,
                child: CupertinoTheme(
                  data: const CupertinoThemeData(
                    textTheme: CupertinoTextThemeData(
                      dateTimePickerTextStyle: TextStyle(
                        fontSize: 22,
                        color: CupertinoColors.label,
                      ),
                    ),
                  ),
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: initial.isAfter(last) ? last : initial,
                    minimumDate: DateTime(2020),
                    maximumDate: last,
                    dateOrder: DatePickerDateOrder.dmy,
                    onDateTimeChanged: (d) =>
                        current = DateTime(d.year, d.month, d.day),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// Valyuta: so'm yoki dollar.
enum Currency {
  uzs('UZS'),
  usd('USD');

  const Currency(this.api);

  final String api;

  static Currency parse(String? s) =>
      s?.toUpperCase() == 'USD' ? Currency.usd : Currency.uzs;
}

/// $ / so'm almashtirgich.
class CurrencyToggle extends StatelessWidget {
  const CurrencyToggle({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
  });

  final Currency value;
  final ValueChanged<Currency> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SegmentedButton<Currency>(
        showSelectedIcon: false,
        segments: const [
          ButtonSegment(value: Currency.uzs, label: Text("so'm")),
          ButtonSegment(value: Currency.usd, label: Text(r'$')),
        ],
        selected: {value},
        onSelectionChanged: enabled ? (s) => onChanged(s.first) : null,
      ),
    );
  }
}

/// Ochiladigan ro'yxat maydoni.
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.required = false,
    this.serverError,
    this.enabled = true,
  });

  final String label;
  final T? value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T?> onChanged;
  final bool required;
  final String? serverError;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l = AppL10n.of(context);
    final current = items.contains(value) ? value : null;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: FormField<T>(
        key: ValueKey('$label-$current-${items.length}'),
        initialValue: current,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        validator: required ? (v) => v == null ? l.commonRequired : null : null,
        builder: (field) => InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: !enabled || items.isEmpty
              ? null
              : () async {
                  final picked = await _pick(context, current);
                  if (picked == null) return;
                  field.didChange(picked);
                  onChanged(picked);
                },
          child: InputDecorator(
            isEmpty: current == null,
            decoration: InputDecoration(
              labelText: required ? req(label) : label,
              errorText: field.errorText ?? serverError,
              enabled: enabled,
              suffixIcon: Icon(
                CupertinoIcons.chevron_down,
                size: 20,
                color: scheme.outline,
              ),
            ),
            child: Text(
              current == null ? '' : itemLabel(current as T),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 18, color: scheme.onSurface),
            ),
          ),
        ),
      ),
    );
  }

  /// iOS uslubidagi tanlash oynasi: pastdan chiqadi, tanlangani ✓ bilan.
  Future<T?> _pick(BuildContext context, T? current) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      return ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Flexible(
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: items.length,
                  separatorBuilder: (_, _) =>
                      const Divider(height: 0.5, indent: 16),
                  itemBuilder: (_, i) {
                    final it = items[i];
                    final sel = it == current;
                    return ListTile(
                      minTileHeight: 54,
                      title: Text(
                        itemLabel(it),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: sel ? FontWeight.w600 : null,
                        ),
                      ),
                      trailing: sel
                          ? Icon(
                              CupertinoIcons.checkmark_alt,
                              color: scheme.primary,
                            )
                          : null,
                      onTap: () => Navigator.pop(ctx, it),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      );
    },
  );
}

/// Katta son maydoni (eski ilovadagidek): o'rtada, katta qalin raqam.
/// Qoldiqdan oshsa ([over]) raqam va chegara qizil bo'ladi.
class BigQtyField extends StatelessWidget {
  const BigQtyField({
    super.key,
    required this.controller,
    required this.label,
    this.over = false,
    this.errorText,
    this.serverError,
    this.onChanged,
    this.autofocus = false,
    this.quickAdd = false,
  });

  final TextEditingController controller;
  final String label;
  final bool over;

  /// Ostida +10 / +14 / +15 tez qo'shish tugmalari (pachka sanog'i).
  final bool quickAdd;
  final String? errorText;
  final String? serverError;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final l = AppL10n.of(context);
    final danger = over
        ? OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: scheme.error, width: 2),
          )
        : null;
    const big = TextStyle(
      fontSize: 36,
      fontWeight: FontWeight.w700,
      fontFeatures: [FontFeature.tabularFigures()],
    );
    final field = Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        autofocus: autofocus,
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(6),
        ],
        textAlign: TextAlign.center,
        style: big.copyWith(color: over ? scheme.error : null),
        autovalidateMode: AutovalidateMode.onUserInteraction,
        onChanged: onChanged,
        validator: (v) =>
            (parseIntInput(v ?? '') ?? 0) <= 0 ? l.commonRequired : null,
        decoration: InputDecoration(
          labelText: req(label),
          floatingLabelBehavior: FloatingLabelBehavior.always,
          hintText: '0',
          hintStyle: big.copyWith(color: scheme.outline),
          errorText: errorText ?? serverError,
          errorMaxLines: 3,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          enabledBorder: danger,
          focusedBorder: danger,
        ),
      ),
    );
    if (!quickAdd) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        field,
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            children: [
              for (final (i, n) in const [10, 14, 15].indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    key: ValueKey('quick_$n'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 48),
                    ),
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      final sum = (parseIntInput(controller.text) ?? 0) + n;
                      controller.text = '${sum > 999999 ? 999999 : sum}';
                      onChanged?.call(controller.text);
                    },
                    child: Text(
                      '+$n',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
