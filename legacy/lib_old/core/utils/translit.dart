/// Узбек кирилл → лотин ўгиргич (1995 алифбоси). Соф Dart: skriptlarda ham ishlatiladi.
class Translit {
  Translit._();

  static const _vowels = 'аеёиоуэюяўАЕЁИОУЭЮЯЎ';
  static final _letter = RegExp(r'[A-Za-zА-Яа-яЁёЎўҚқҒғҲҳ]');
  static final _upper = RegExp(r'[A-ZА-ЯЁЎҚҒҲ]');

  static const _map = {
    'а': 'a',
    'б': 'b',
    'в': 'v',
    'г': 'g',
    'д': 'd',
    'ж': 'j',
    'з': 'z',
    'и': 'i',
    'й': 'y',
    'к': 'k',
    'л': 'l',
    'м': 'm',
    'н': 'n',
    'о': 'o',
    'п': 'p',
    'р': 'r',
    'с': 's',
    'т': 't',
    'у': 'u',
    'ф': 'f',
    'х': 'x',
    'ч': 'ch',
    'ш': 'sh',
    'щ': 'shch',
    'ы': 'i',
    'э': 'e',
    'ю': 'yu',
    'я': 'ya',
    'ё': 'yo',
    'ў': 'oʻ',
    'қ': 'q',
    'ғ': 'gʻ',
    'ҳ': 'h',
    'ъ': 'ʼ',
    'ь': '',
  };

  static String toLatin(String input) {
    final r = input.runes.map(String.fromCharCode).toList();
    final b = StringBuffer();
    for (var i = 0; i < r.length; i++) {
      final c = r[i];
      final lower = c.toLowerCase();
      final prev = i > 0 ? r[i - 1] : null;
      String? lat;
      if (lower == 'е') {
        final afterVowel =
            prev != null &&
            (_vowels.contains(prev) || prev == 'ъ' || prev == 'Ъ');
        lat = (prev == null || !_letter.hasMatch(prev) || afterVowel)
            ? 'ye'
            : 'e';
      } else if (lower == 'ц') {
        lat = prev != null && _vowels.contains(prev) ? 'ts' : 's';
      } else {
        lat = _map[lower];
      }
      if (lat == null) {
        b.write(c);
        continue;
      }
      if (c == lower || lat.isEmpty) {
        b.write(lat);
      } else if (lat.length == 1) {
        b.write(lat.toUpperCase());
      } else {
        final next = i + 1 < r.length ? r[i + 1] : null;
        final shout =
            (next != null && _upper.hasMatch(next)) ||
            (prev != null && _upper.hasMatch(prev));
        b.write(
          shout ? lat.toUpperCase() : lat[0].toUpperCase() + lat.substring(1),
        );
      }
    }
    return b.toString();
  }

  /// ICU `{...}` ichini o'zgartirmaydi.
  static String toLatinIcu(String input) {
    final out = StringBuffer();
    final chunk = StringBuffer();
    var depth = 0;
    void flush() {
      out.write(toLatin(chunk.toString()));
      chunk.clear();
    }

    for (final ch in input.split('')) {
      if (ch == '{') {
        if (depth == 0) flush();
        depth++;
        out.write(ch);
      } else if (ch == '}') {
        depth--;
        out.write(ch);
      } else if (depth > 0) {
        out.write(ch);
      } else {
        chunk.write(ch);
      }
    }
    flush();
    return out.toString();
  }
}
