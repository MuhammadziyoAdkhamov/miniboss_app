/// Sotuvda rang tanlash: bitta modeldan bir nechta rang va har biriga son.
///
/// Server sotuvida rang maydoni yo'q (DEMO). Ranglar qoldig'i
/// `/shared/stock_colors` (model × filial) da turadi; sotuvda shu hujjat
/// kamaytiriladi, bekor qilinsa qaytariladi. Qaysi rangdan nechta sotilgani
/// sotuv izohida `{rang m=.. f=..: Qizil=10; Oq=15}` ko'rinishida saqlanadi.
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/shared/shared_docs.dart';
import '../../../theme/tokens.dart';
import '../domain/sale.dart';
import '../sales_strings.dart';
import 'stock_colors.dart';

/// Rangi ajratilmagan qoldiq kaliti (hujjatda yo'q, faqat ko'rsatish uchun).
const unassignedColorKey = '~';
const unassignedColorLabel = 'Rangi yozilmagan';

String colorLabel(String key) =>
    key == unassignedColorKey ? unassignedColorLabel : key;

/// Bitta rang: qaysi filialda nechta bor.
class SaleColor {
  const SaleColor(this.key, this.byFilial);

  /// Rang nomi yoki [unassignedColorKey].
  final String key;
  final Map<int, int> byFilial;

  int get qty => byFilial.values.fold(0, (a, b) => a + b);
  String get label => colorLabel(key);
  bool get fromDoc => key != unassignedColorKey;
}

/// Filial qoldiqlari va ranglar hujjatlaridan rang ro'yxati.
///
/// Hujjatdagi ranglar filial qoldig'idan oshsa (eskirgan), filial
/// qoldig'igacha qisqartiriladi. Qolgani — "Rangi yozilmagan".
List<SaleColor> buildSaleColors(
  Map<int, int> filialQty,
  Map<int, List<StockColorLine>> docs,
) {
  final byKey = <String, Map<int, int>>{};
  final filials = filialQty.keys.toList()..sort();
  for (final f in filials) {
    var left = filialQty[f]!;
    if (left <= 0) continue;
    for (final line in docs[f] ?? const <StockColorLine>[]) {
      if (left <= 0) break;
      final take = line.qty < left ? line.qty : left;
      if (take <= 0) continue;
      final name = line.name.trim();
      if (name.isEmpty) continue;
      (byKey[name] ??= {})[f] = (byKey[name]![f] ?? 0) + take;
      left -= take;
    }
    if (left > 0) {
      (byKey[unassignedColorKey] ??= {})[f] = left;
    }
  }
  final out = [for (final e in byKey.entries) SaleColor(e.key, e.value)];
  // Ajratilmagan qoldiq oxirida.
  out.sort((a, b) {
    if (a.fromDoc != b.fromDoc) return a.fromDoc ? -1 : 1;
    return 0;
  });
  return out;
}

/// [qty] donani filiallardan taqsimlash (kichik id dan boshlab).
Map<int, int> allocateColor(SaleColor c, int qty) {
  final out = <int, int>{};
  var left = qty;
  for (final f in c.byFilial.keys.toList()..sort()) {
    if (left <= 0) break;
    final have = c.byFilial[f]!;
    final take = have < left ? have : left;
    if (take > 0) out[f] = take;
    left -= take;
  }
  return out;
}

/// Sotuvdagi bitta (model, filial) bo'yicha ranglar.
class ColorSaleTag {
  const ColorSaleTag(this.modelId, this.filialId, this.colors);

  final int modelId;
  final int filialId;

  /// Rang kaliti → dona.
  final Map<String, int> colors;

  int get qty => colors.values.fold(0, (a, b) => a + b);

  String encode() {
    final parts = [
      for (final e in colors.entries)
        '${e.key.replaceAll(RegExp('[;=}]'), ' ')}=${e.value}',
    ];
    return '{rang m=$modelId f=$filialId: ${parts.join('; ')}}';
  }

  static final _re = RegExp(r'\{rang m=(\d+) f=(\d+): ([^}]*)\}');

  static List<ColorSaleTag> parse(String? note) {
    if (note == null || note.isEmpty) return const [];
    return [
      for (final m in _re.allMatches(note))
        ColorSaleTag(int.parse(m[1]!), int.parse(m[2]!), {
          for (final p in m[3]!.split(';'))
            if (p.contains('='))
              p.substring(0, p.lastIndexOf('=')).trim():
                  int.tryParse(p.substring(p.lastIndexOf('=') + 1).trim()) ?? 0,
        }),
    ];
  }

  /// Izohdan teglarni olib tashlab, faqat odam yozgan matn.
  static String stripTags(String? note) =>
      (note ?? '').replaceAll(_re, '').trim();
}

/// Ranglar hujjatiga o'zgarish yozish: [sign] −1 sotuvda, +1 bekor qilinganda.
/// Xato bo'lsa — matn qaytadi (sotuvning o'zi bekor qilinmaydi).
Future<List<String>> applyColorTags(
  SharedDocs docs,
  List<ColorSaleTag> tags,
  int sign,
) async {
  final errors = <String>[];
  for (final t in tags) {
    final delta = {
      for (final e in t.colors.entries)
        if (e.key != unassignedColorKey) e.key: e.value,
    };
    if (delta.isEmpty || t.filialId == ownStockFilial) continue;
    final doc = docRef(
      'stock_colors',
      entityId: t.modelId,
      filialId: t.filialId,
    );
    try {
      final data = await docs.load(doc);
      final lines = <String, int>{};
      if (data is List) {
        for (final l in data.map(StockColorLine.fromJson)) {
          if (l == null) continue;
          lines[l.name] = (lines[l.name] ?? 0) + l.qty;
        }
      }
      delta.forEach((name, q) {
        final v = (lines[name] ?? 0) + sign * q;
        lines[name] = v < 0 ? 0 : v;
      });
      await docs.save(doc, [
        for (final e in lines.entries)
          if (e.value > 0) StockColorLine(e.key, e.value).toJson(),
      ]);
    } on Object catch (e) {
      errors.add('$e');
    }
  }
  return errors;
}

/// Filiali noma'lum qoldiq (sotuvchining o'zida): server o'zi tanlaydi.
const ownStockFilial = 0;

/// Model qatorining filial qoldiqlari ([onlyFilial] tanlansa faqat shu).
Map<int, int> filialQtyOf(SellerStockRow m, int? onlyFilial) {
  final out = <int, int>{};
  for (final f in m.byFilial) {
    if (f.qty <= 0) continue;
    if (onlyFilial != null && f.filialId != onlyFilial) continue;
    out[f.filialId] = (out[f.filialId] ?? 0) + f.qty;
  }
  // Sotuvchining o'zidagi (omborchi bergan) dona filiallar ro'yxatiga
  // kirmasa: [ownStockFilial] kaliti bilan, filial ko'rsatilmay sotiladi.
  if (onlyFilial == null) {
    final inFilials = out.values.fold(0, (a, b) => a + b);
    if (m.qty > inFilials) out[ownStockFilial] = m.qty - inFilials;
  }
  return out;
}

/// Ranglar ro'yxati (hujjatlar yuklanib bo'lgach). Hujjat o'qilmasa,
/// o'sha filial butunlay "Rangi yozilmagan" bo'ladi va [failed] = true.
typedef SaleColorsState = ({List<SaleColor> colors, bool failed, bool loading});

SaleColorsState watchSaleColors(
  WidgetRef ref,
  int modelId,
  Map<int, int> filialQty,
) {
  final docs = <int, List<StockColorLine>>{};
  var failed = false;
  var loading = false;
  for (final f in filialQty.keys) {
    if (f == ownStockFilial) continue;
    final v = ref.watch(
      stockColorsProvider(
        docRef('stock_colors', entityId: modelId, filialId: f),
      ),
    );
    if (v.hasValue) {
      docs[f] = v.value!;
    } else if (v.hasError) {
      failed = true;
    } else {
      loading = true;
    }
  }
  return (
    colors: buildSaleColors(filialQty, docs),
    failed: failed,
    loading: loading,
  );
}

/// Rang tanlash bloki: chiplar (bir nechtasini tanlash mumkin) va har
/// tanlangan rang tagida son maydoni.
class SaleColorPicker extends ConsumerWidget {
  const SaleColorPicker({
    super.key,
    required this.modelId,
    required this.filialQty,
    required this.selected,
    required this.onChanged,
  });

  final int modelId;
  final Map<int, int> filialQty;

  /// Tanlangan rang kaliti → son maydoni.
  final Map<String, TextEditingController> selected;

  /// Tanlov yoki son o'zgardi; [colors] — joriy ranglar ro'yxati.
  final ValueChanged<List<SaleColor>> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final st = watchSaleColors(ref, modelId, filialQty);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    if (st.loading) {
      return const Padding(
        padding: EdgeInsets.all(AppSpace.md),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final colors = st.colors;
    // Ro'yxatda yo'q bo'lib qolgan tanlovlarni tozalash keyingi kadrda.
    final stale = selected.keys
        .where((k) => !colors.any((c) => c.key == k))
        .toList();
    if (stale.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        for (final k in stale) {
          selected.remove(k)?.dispose();
        }
        onChanged(colors);
      });
    }
    // Bitta rang bo'lsa, o'zi tanlanadi.
    if (colors.length == 1 && selected.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (selected.isNotEmpty) return;
        selected[colors.single.key] = TextEditingController();
        onChanged(colors);
      });
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: AppSpace.sm),
        Text('Ranglar *', style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Bir nechta rangni tanlang va har biriga sonini yozing',
          style: TextStyle(fontSize: AppFont.body, color: scheme.outline),
        ),
        if (st.failed)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              "Ranglar qoldig'i o'qilmadi: hammasi \"$unassignedColorLabel\" "
              "bo'lib ko'rinmoqda",
              style: TextStyle(fontSize: AppFont.body, color: scheme.error),
            ),
          ),
        const SizedBox(height: AppSpace.sm),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final c in colors)
              FilterChip(
                label: Text(
                  '${c.label} · ${c.qty}',
                  style: const TextStyle(fontSize: AppFont.body),
                ),
                selected: selected.containsKey(c.key),
                onSelected: (on) {
                  if (on) {
                    selected[c.key] = TextEditingController();
                  } else {
                    selected.remove(c.key)?.dispose();
                  }
                  onChanged(colors);
                },
              ),
          ],
        ),
        for (final c in colors)
          if (selected.containsKey(c.key))
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.sm),
              child: TextField(
                controller: selected[c.key],
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: const TextStyle(fontSize: 18),
                decoration: InputDecoration(
                  labelText: '${c.label} — soni',
                  helperText: SalesStrings.available(c.qty),
                  errorText: colorQtyError(selected[c.key]!.text, c.qty),
                ),
                onChanged: (_) => onChanged(colors),
              ),
            ),
      ],
    );
  }
}

/// Rang soni xatosi: bo'sh, 0 yoki qoldiqdan ko'p.
String? colorQtyError(String text, int available) {
  final t = text.trim();
  if (t.isEmpty) return null;
  final v = int.tryParse(t) ?? 0;
  if (v <= 0) return '0 dan katta son yozing';
  if (v > available) {
    return "Omborda faqat $available dona bor (${v - available} dona ko'p)";
  }
  return null;
}
