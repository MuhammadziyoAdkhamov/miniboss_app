import 'package:decimal/decimal.dart';

import '../../../core/network/api_mode.dart';
import '../../../core/utils/format.dart';
import '../../ish_yozish/domain/stock_chain.dart';
import '../../ish_yozish/domain/work_models.dart';

/// Narx qo'yiladigan bosqichlar (server kodlari), formadagi tartibda.
/// Eski "dtf" bosqichi bu yerda yo'q: DTF endi ish haqi emas, tannarx.
const priceStages = [
  'bichuv',
  'averlok',
  'tikuv',
  'raspa',
  'chistka',
  'piston',
  'dazmol',
  'upakovka',
];

/// Zanjir bosqichi → narx bosqichi kodi (/modellar/{id}/narxlar).
const _stageOfStep = {
  ChainStep.cutting: 'bichuv',
  ChainStep.averlok: 'averlok',
  ChainStep.sewing: 'tikuv',
  ChainStep.raspa: 'raspa',
  ChainStep.cleaning: 'chistka',
  ChainStep.piston: 'piston',
  ChainStep.ironing: 'dazmol',
  ChainStep.packaging: 'upakovka',
};

/// Bo'lim qaysi narx bosqichiga tegishli: avval server `bosqich` maydoni,
/// bo'lmasa nomidan (zanjirdagi kabi). Tanilmasa null.
String? priceStageOf(Department d) {
  if (priceStages.contains(d.stage)) return d.stage;
  return _stageOfStep[chainStepOf(d)];
}

/// Model filialida bo'limi bor bosqichlar (server boshqasini 400 bilan
/// qaytaradi). [branchId] null — model hamma filialga umumiy.
Set<String> stagesWithDepartments(
  List<Department> departments,
  int? branchId,
) => {
  for (final d in departments)
    if (branchId == null || d.branchId == null || d.branchId == branchId)
      ?priceStageOf(d),
};

/// DTF (pechat) qatori: bosqich ostida joy (Ko'krak, Orqa) va 1 komplekt
/// narxi. Ish haqi emas — tannarxga qo'shiladi.
class DtfLine {
  const DtfLine({
    required this.stage,
    required this.place,
    required this.price,
  });
  final String stage;
  final String place;
  final Decimal price;

  factory DtfLine.fromJson(Map<String, dynamic> j) => DtfLine(
    stage: j['bosqich']?.toString() ?? '',
    place: j['joy']?.toString() ?? '',
    price: dec(j['narx']),
  );

  Map<String, dynamic> toJson() => {
    'bosqich': stage,
    'joy': place.trim(),
    'narx': price.toString(),
  };

  @override
  bool operator ==(Object other) =>
      other is DtfLine &&
      other.stage == stage &&
      other.place.trim() == place.trim() &&
      other.price == price;

  @override
  int get hashCode => Object.hash(stage, place.trim(), price);
}

/// Model narxlari: bosqich → 1 komplekt ASOSIY narxi (qo'shimcha xizmatsiz),
/// qo'shimcha xizmat (har bosqich narxiga qo'shiladi) va DTF qatorlari.
class ModelPrices {
  ModelPrices({
    this.base = const {},
    this.extraName,
    Decimal? extra,
    this.dtf = const [],
  }) : extra = extra ?? Decimal.zero;

  /// Bosqich kodi → asosiy narx. Kalit yo'q — narx qo'yilmagan.
  final Map<String, Decimal> base;
  final String? extraName;

  /// Qo'shimcha xizmat narxi (1 komplekt, har bosqichga qo'shiladi).
  final Decimal extra;
  final List<DtfLine> dtf;

  factory ModelPrices.fromJson(Map<String, dynamic> j) => ModelPrices(
    base: {
      for (final r in asRows(j['bosqichlar']))
        if (priceStages.contains(r['bosqich']))
          r['bosqich'] as String: dec(r['narx']),
    },
    extraName: j['qoshimcha_xizmat_nomi'] as String?,
    extra: dec(j['qoshimcha_xizmat_narxi'] ?? 0),
    dtf: [for (final r in asRows(j['dtf_qatorlar'])) DtfLine.fromJson(r)],
  );

  /// Bosqich ishchisi oladigan narx: asosiy + qo'shimcha xizmat.
  Decimal? effective(String stage) =>
      base[stage] == null ? null : base[stage]! + extra;

  /// 1 komplekt ish haqi: narxi bor har bosqich (asosiy + qo'shimcha).
  Decimal get wageTotal =>
      base.values.fold(Decimal.zero, (a, b) => a + b + extra);

  /// 1 komplekt DTF jami (tannarxga, ish haqiga emas).
  Decimal get dtfTotal => dtf.fold(Decimal.zero, (a, l) => a + l.price);

  /// Tannarx = material + ish haqi + DTF; material noma'lum bo'lsa null.
  Decimal? costPrice(Decimal? material) =>
      material == null ? null : material + wageTotal + dtfTotal;

  /// Faqat [stages] bosqichlari (narx va DTF) — formada ko'rinadigan va
  /// saqlanadiganlari.
  ModelPrices only(Set<String> stages) => ModelPrices(
    base: {
      for (final MapEntry(:key, :value) in base.entries)
        if (stages.contains(key)) key: value,
    },
    extraName: extraName,
    extra: extra,
    dtf: [
      for (final l in dtf)
        if (stages.contains(l.stage)) l,
    ],
  );

  /// PUT /modellar/{id}/narxlar tanasi. Faqat [allowed] (filialda bo'limi
  /// bor) bosqichlar ketadi; ular yo'q bo'lsa null (yuboriladigan narx yo'q).
  /// [previous] da narxi bo'lib, endi o'chirilgan bosqich 0 bilan ketadi
  /// (server bosqichni ro'yxatda bo'lmasa o'zgartirmaydi).
  Map<String, dynamic>? toPutJson({
    required DateTime date,
    required Set<String> allowed,
    ModelPrices? previous,
  }) {
    final stages = [
      for (final s in priceStages)
        if (allowed.contains(s))
          if (base[s] case final v?)
            {'bosqich': s, 'narx': v.toString()}
          else if (previous?.base[s] != null &&
              previous!.base[s]! > Decimal.zero)
            {'bosqich': s, 'narx': '0'},
    ];
    if (stages.isEmpty) return null;
    final name = extraName?.trim() ?? '';
    final hasExtra = name.isNotEmpty && extra > Decimal.zero;
    return {
      'amal_boshi': apiDate(date),
      'bosqichlar': stages,
      'qoshimcha_xizmat_nomi': hasExtra ? name : null,
      'qoshimcha_xizmat_narxi': hasExtra ? extra.toString() : '0',
      'dtf_qatorlar': [
        for (final l in dtf)
          if (l.place.trim().isNotEmpty) l.toJson(),
      ],
    };
  }

  /// Saqlashga arzigulik farq bormi (bir xil narx qayta yozilmasin).
  bool sameAs(ModelPrices o) {
    if (base.length != o.base.length) return false;
    for (final MapEntry(:key, :value) in base.entries) {
      if (o.base[key] != value) return false;
    }
    final n1 = extra > Decimal.zero ? (extraName?.trim() ?? '') : '';
    final n2 = o.extra > Decimal.zero ? (o.extraName?.trim() ?? '') : '';
    if (n1 != n2 || extra != o.extra) return false;
    if (dtf.length != o.dtf.length) return false;
    for (var i = 0; i < dtf.length; i++) {
      if (dtf[i] != o.dtf[i]) return false;
    }
    return true;
  }
}
