/// DEMO (TZ 2-versiya, 8-band): serverda hali xarajat turi, kategoriya,
/// miqdor va o'lchov maydonlari yo'q. Backend qo'shguncha ular `name` va
/// `note` ichida saqlanadi:
///
/// * name   = `"<Kategoriya>: <Nomi>"`
/// * amount = miqdor × 1 birlik narxi (bozor xaridi) yoki summa
/// * note   = "[Bozor xaridi|Ip|200|dona|1500] qayerdan olingani"
///            yoki "[Boshqa xarajat|Ijara] izoh"
///
/// Tegsiz eski xarajatlar — "Boshqa xarajat", kategoriya "Boshqa".
library;

import 'package:decimal/decimal.dart';

import '../../reference/reference_data.dart';

/// Tegsiz (eski) xarajatlar kategoriyasi.
const kDefaultExpenseCategory = 'Boshqa';

/// Xarajatning server maydonlaridan tiklangan qismlari.
class ExpenseMeta {
  const ExpenseMeta({
    required this.kind,
    required this.category,
    required this.title,
    this.qty,
    this.unit,
    this.unitPrice,
    this.note,
  });

  final ExpenseKind kind;
  final String category;

  /// Kategoriyasiz nom ("Zamok 20 sm").
  final String title;
  final Decimal? qty;
  final String? unit;
  final Decimal? unitPrice;

  /// Foydalanuvchi izohi (tegsiz).
  final String? note;

  /// Bozor xaridi va miqdor hamda narx ma'lum.
  bool get hasQty =>
      kind == ExpenseKind.market && qty != null && unitPrice != null;
}

/// Serverga yuboriladigan maydonlar.
typedef ExpenseServerFields = ({String name, String amount, String note});

/// Teg ichida ajratgich bo'lib qolmasin.
String _safe(String s) =>
    s.replaceAll('|', '/').replaceAll('[', '(').replaceAll(']', ')').trim();

/// Forma qiymatlarini server maydonlariga aylantiradi (demo kodlash).
/// Bozor xaridida summa = [qty] × [unitPrice], boshqa xarajatda [sum].
ExpenseServerFields encodeExpenseMeta({
  required ExpenseKind kind,
  required String category,
  required String title,
  Decimal? qty,
  String? unit,
  Decimal? unitPrice,
  Decimal? sum,
  String? note,
}) {
  final cat = _safe(category);
  final name = title.trim();
  final userNote = note?.trim() ?? '';
  final Decimal amount;
  final String tag;
  switch (kind) {
    case ExpenseKind.market:
      final q = qty ?? Decimal.zero;
      final p = unitPrice ?? Decimal.zero;
      amount = q * p;
      tag = '[${kind.label}|$cat|$q|${_safe(unit ?? '')}|$p]';
    case ExpenseKind.other:
      amount = sum ?? Decimal.zero;
      tag = '[${kind.label}|$cat]';
  }
  return (
    name: cat.isEmpty ? name : '$cat: $name',
    amount: amount.round(scale: 2).toString(),
    note: userNote.isEmpty ? tag : '$tag $userNote',
  );
}

final _tagRe = RegExp(r'^\s*\[([^\]]*)\]\s*');

ExpenseKind? _kindOf(String label) {
  final l = label.trim();
  for (final k in ExpenseKind.values) {
    if (k.label == l) return k;
  }
  return null;
}

String _stripCategory(String name, String category) {
  final n = name.trim();
  final prefix = '$category: ';
  if (category.isNotEmpty && n.startsWith(prefix)) {
    return n.substring(prefix.length).trim();
  }
  return n;
}

/// Server maydonlaridan tur, kategoriya, miqdor va toza izohni tiklaydi.
ExpenseMeta parseExpenseMeta(String name, String? note) {
  final raw = note ?? '';
  final m = _tagRe.firstMatch(raw);
  if (m != null) {
    final parts = m.group(1)!.split('|').map((p) => p.trim()).toList();
    final kind = _kindOf(parts.first);
    if (kind != null && parts.length >= 2) {
      final rest = raw.substring(m.end).trim();
      final isMarket = kind == ExpenseKind.market && parts.length >= 5;
      return ExpenseMeta(
        kind: kind,
        category: parts[1].isEmpty ? kDefaultExpenseCategory : parts[1],
        title: _stripCategory(name, parts[1]),
        qty: isMarket ? Decimal.tryParse(parts[2]) : null,
        unit: isMarket && parts[3].isNotEmpty ? parts[3] : null,
        unitPrice: isMarket ? Decimal.tryParse(parts[4]) : null,
        note: rest.isEmpty ? null : rest,
      );
    }
  }
  final n = raw.trim();
  return ExpenseMeta(
    kind: ExpenseKind.other,
    category: kDefaultExpenseCategory,
    title: name.trim(),
    note: n.isEmpty ? null : n,
  );
}
