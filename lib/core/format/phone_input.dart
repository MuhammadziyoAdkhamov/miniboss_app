import 'package:flutter/services.dart';

import 'phone.dart';

/// Telefon maydoni: "+998 90 123 45 67". `+998` o'chmaydi, raqamlar 2-3-2-2
/// bo'lib ajraladi, 9 ta raqamdan oshmaydi. Kursor raqamlar orasida to'g'ri
/// joyda qoladi.
class UzPhoneFormatter extends TextInputFormatter {
  const UzPhoneFormatter();

  static const prefix = '+998 ';

  static final _nonDigit = RegExp(r'\D');

  /// 9 ta mahalliy raqamni ko'rinishga keltiradi: "901234567" →
  /// "+998 90 123 45 67".
  static String format(String local) {
    final b = StringBuffer(prefix);
    for (var i = 0; i < local.length; i++) {
      if (i == 2 || i == 5 || i == 7) b.write(' ');
      b.write(local[i]);
    }
    return b.toString();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final raw = newValue.text;
    final end = newValue.selection.end.clamp(0, raw.length);
    var digits = raw.replaceAll(_nonDigit, '');
    var beforeCursor = raw.substring(0, end).replaceAll(_nonDigit, '').length;
    if (digits.startsWith('998')) {
      digits = digits.substring(3);
      beforeCursor -= 3;
    }
    if (digits.length > 9) digits = digits.substring(0, 9);
    beforeCursor = beforeCursor.clamp(0, digits.length);
    final text = format(digits);
    var offset = prefix.length;
    var seen = 0;
    while (offset < text.length && seen < beforeCursor) {
      if (text.codeUnitAt(offset) != 0x20) seen++;
      offset++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}

/// Maydon uchun boshlang'ich matn: mavjud raqam ko'rinishda, bo'lmasa "+998 ".
String phoneFieldText(String? raw) {
  if (raw == null || raw.trim().isEmpty) return UzPhoneFormatter.prefix;
  final shown = formatPhone(raw);
  return shown.startsWith('+998') ? shown : raw;
}

/// Maydondagi 9 ta mahalliy raqam ("90 123 45 67" qismi).
String phoneLocalDigits(String text) {
  var d = text.replaceAll(RegExp(r'\D'), '');
  if (d.startsWith('998')) d = d.substring(3);
  return d;
}

/// Serverga yuboriladigan ko'rinish: "+998901234567". Raqam kiritilmagan
/// bo'lsa — bo'sh satr.
String phoneForApi(String text) {
  final d = phoneLocalDigits(text);
  return d.isEmpty ? '' : '+998$d';
}

/// To'liq raqam (9 ta) kiritilganmi.
bool isPhoneComplete(String text) => phoneLocalDigits(text).length == 9;
