import 'dart:convert';
import 'dart:io';

import 'package:miniboss/core/utils/translit.dart';

/// lib/l10n/app_uz_Cyrl.arb (manba) → lib/l10n/app_uz.arb (lotin).
void main() {
  final src = jsonDecode(File('lib/l10n/app_uz_Cyrl.arb').readAsStringSync(encoding: utf8))
      as Map<String, dynamic>;
  final out = <String, dynamic>{};
  src.forEach((k, v) {
    if (k.startsWith('@')) return;
    out[k] = Translit.toLatinIcu(v as String);
  });
  File('lib/l10n/app_uz.arb').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(out)}\n',
    encoding: utf8,
  );
  stdout.writeln('app_uz.arb: ${out.length} kalit');
}
