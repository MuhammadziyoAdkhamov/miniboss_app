/// Xarajat turi va kategoriyasi (TZ 2-versiya, 8-band) — DEMO.
///
/// Serverda hali bu maydonlar yo'q, shuning uchun tur, kategoriya, miqdor va
/// birlik izoh (note) boshiga prefiks sifatida yoziladi:
/// `[Bozor xaridi · Ip · 5 kg] foydalanuvchi izohi`. Backend maydonlarni
/// qo'shgach shu fayl olib tashlanadi.
library;

import 'package:flutter/material.dart';

import '../../reference/reference_data.dart';

/// Izohdan ajratilgan demo ma'lumotlar.
@immutable
class ExpenseKindInfo {
  const ExpenseKindInfo({
    required this.kind,
    this.category,
    this.quantity,
    this.unit,
    this.note = '',
  });

  final ExpenseKind kind;
  final String? category;
  final String? quantity;
  final String? unit;

  /// Prefikssiz foydalanuvchi izohi.
  final String note;
}

final _prefixRe = RegExp(r'^\[([^\]]*)\]\s*');

/// Izohni tahlil qiladi; prefiks bo'lmasa — "Boshqa xarajat".
ExpenseKindInfo parseExpenseNote(String? raw) {
  final text = raw ?? '';
  final m = _prefixRe.firstMatch(text);
  if (m == null) {
    return ExpenseKindInfo(kind: ExpenseKind.other, note: text.trim());
  }
  final parts = m.group(1)!.split(' · ').map((s) => s.trim()).toList();
  ExpenseKind? kind;
  for (final k in ExpenseKind.values) {
    if (parts.isNotEmpty && parts.first == k.label) kind = k;
  }
  if (kind == null) {
    // Bizning prefiks emas — izoh o'zgarmaydi.
    return ExpenseKindInfo(kind: ExpenseKind.other, note: text.trim());
  }
  String? category;
  String? qty;
  String? unit;
  if (parts.length > 1 && parts[1].isNotEmpty) category = parts[1];
  if (parts.length > 2 && parts[2].isNotEmpty) {
    final q = parts[2];
    final sp = q.lastIndexOf(' ');
    if (sp > 0 && kMarketUnits.contains(q.substring(sp + 1))) {
      qty = q.substring(0, sp);
      unit = q.substring(sp + 1);
    } else {
      qty = q;
    }
  }
  return ExpenseKindInfo(
    kind: kind,
    category: category,
    quantity: qty,
    unit: unit,
    note: text.substring(m.end).trim(),
  );
}

/// Serverga yuboriladigan izoh: prefiks + foydalanuvchi izohi.
String buildExpenseNote({
  required ExpenseKind kind,
  String? category,
  String? quantity,
  String? unit,
  required String note,
}) {
  final parts = <String>[kind.label];
  final c = category?.trim() ?? '';
  final q = quantity?.trim() ?? '';
  if (c.isNotEmpty || q.isNotEmpty) parts.add(c);
  if (kind == ExpenseKind.market && q.isNotEmpty) {
    parts.add([q, if ((unit ?? '').isNotEmpty) unit].join(' '));
  }
  final prefix = '[${parts.join(' · ')}]';
  final n = note.trim();
  return n.isEmpty ? prefix : '$prefix $n';
}

/// Kichik to'q sariq "Demo" belgisi.
class DemoBadge extends StatelessWidget {
  const DemoBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.orange),
      ),
      child: const Text(
        'Demo',
        style: TextStyle(
          color: Colors.orange,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
