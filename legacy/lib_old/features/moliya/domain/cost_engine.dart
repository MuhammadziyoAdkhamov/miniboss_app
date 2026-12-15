import 'package:decimal/decimal.dart';

import '../../../core/network/api_mode.dart';
import '../../../core/utils/format.dart';

/// Tannarx va foyda — serverda hisoblanadi (`app/services/tannarx.py`), bu
/// yerda faqat javob shakllari. Hamma telefon bir xil son ko'radi, ma'lumot
/// ko'paysa ham telefon sekinlashmaydi.
///
/// Qoidalar (bos daftaridagi hisob bilan bir xil):
/// - 1 kg mato narxi = shu mato kirimlarining o'rtacha og'irlikli narxi.
/// - Material 1 qismga = kesishlarda olingan mato qiymati ÷ bichilgan qismlar
///   (1 nastel 1.2 kg × 6$ / 12 = 0.60$). Kesish yo'q bo'lsa — nastel normasi.
/// - Ish haqi 1 qismga = har bosqichda haqiqatda to'langan o'rtacha narx;
///   bosqichda hali ish bo'lmasa — belgilangan narx.
/// - Davr foydasi = tushum − sotilganlar tannarxi − xarajatlar − brak.

Decimal? _decOrNull(Object? v) => v == null ? null : dec(v);

/// Model bo'yicha tannarx (`GET /hisobotlar/tannarxlar`).
class ModelCost {
  const ModelCost({
    required this.modelId,
    required this.material,
    required this.laborByType,
    this.partCostByType = const {},
    this.stagesByType = const {},
    this.materialFromStandard = false,
    this.cutPieces = 0,
    Decimal? extraService,
    this.extraServiceName,
    this.setCost,
    this.overheadPerPart,
  }) : _extra = extraService;

  factory ModelCost.fromJson(Map<String, dynamic> j) {
    final parts = asRows(j['qismlar']);
    return ModelCost(
      modelId: asInt(j['model_id']) ?? 0,
      material: _decOrNull(j['material']),
      materialFromStandard: j['material_taxminiy'] == true,
      cutPieces: asInt(j['bichilgan_qism']) ?? 0,
      laborByType: {
        for (final p in parts) asInt(p['tur_id']) ?? 0: dec(p['ish_haqi']),
      },
      partCostByType: {
        for (final p in parts)
          asInt(p['tur_id']) ?? 0: _decOrNull(p['tannarx']),
      },
      stagesByType: {
        for (final p in parts)
          asInt(p['tur_id']) ?? 0: {
            for (final MapEntry(:key, :value)
                in ((p['bosqichlar'] as Map?) ?? const {}).entries)
              key.toString(): dec(value),
          },
      },
      extraService: dec(j['qoshimcha_xizmat'] ?? 0),
      extraServiceName: j['qoshimcha_xizmat_nomi'] as String?,
      setCost: _decOrNull(j['komplekt_tannarx']),
      overheadPerPart: _decOrNull(j['umumiy_xarajat_dona']),
    );
  }

  final int modelId;

  /// Material 1 qismga; null — mato ma'lumoti yo'q.
  final Decimal? material;

  /// Nastel normasidan (taxminiy) — hali haqiqiy kesish yo'q.
  final bool materialFromStandard;

  /// Qism (tur) → 1 dona ish haqi.
  final Map<int, Decimal> laborByType;

  /// Qism (tur) → 1 dona tannarx (qo'shimcha xizmat ulushi bilan).
  final Map<int, Decimal?> partCostByType;

  /// Qism → bosqich → 1 dona narx.
  final Map<int, Map<String, Decimal>> stagesByType;

  /// Mato bilan bichilgan qismlar soni (hisob asosi).
  final int cutPieces;

  /// Qo'shimcha xizmat (komplektga bir marta).
  final Decimal? _extra;
  Decimal get extraService => _extra ?? Decimal.zero;
  final String? extraServiceName;

  /// Komplekt tannarxi; material yoki ish haqi noma'lum bo'lsa null.
  final Decimal? setCost;

  /// Umumiy xarajat 1 qismga (o'tgan oy, ma'lumot uchun).
  final Decimal? overheadPerPart;

  Decimal? partCost(int typeId) => partCostByType[typeId];
  Decimal get setLabor =>
      laborByType.values.fold(Decimal.zero, (a, b) => a + b);
  int get partCount => laborByType.length;
}

class ModelProfit {
  ModelProfit(this.modelId);
  final int modelId;
  int parts = 0;
  Decimal income = Decimal.zero;
  Decimal cost = Decimal.zero;
  bool costKnown = true;
  Decimal get profit => income - cost;
}

/// Davr natijasi (`GET /hisobotlar/foyda`), bitta filial yoki umumiy.
class ProfitReport {
  const ProfitReport({
    required this.income,
    required this.costOfSales,
    required this.expenses,
    required this.fabricDefects,
    required this.pieceDefects,
    required this.profit,
    this.defectPieces = 0,
    this.soldParts = 0,
    this.unpricedSales = 0,
    this.uncostedSales = 0,
    this.byModel = const {},
    this.expensesByKind = const {},
    this.overheadPerPart,
    this.marginPercent,
  });

  factory ProfitReport.fromJson(Map<String, dynamic> j) => ProfitReport(
    income: dec(j['tushum']),
    costOfSales: dec(j['sotuv_tannarxi']),
    expenses: dec(j['xarajatlar']),
    fabricDefects: dec(j['mato_braki']),
    pieceDefects: dec(j['dona_braki']),
    defectPieces: asInt(j['brak_dona']) ?? 0,
    profit: dec(j['foyda']),
    marginPercent: asInt(j['foyda_foiz']),
    soldParts: asInt(j['sotilgan_dona']) ?? 0,
    unpricedSales: asInt(j['narxsiz_sotuvlar']) ?? 0,
    uncostedSales: asInt(j['tannarxsiz_dona']) ?? 0,
    overheadPerPart: _decOrNull(j['umumiy_xarajat_dona']),
    expensesByKind: {
      for (final MapEntry(:key, :value)
          in ((j['xarajat_turlari'] as Map?) ?? const {}).entries)
        key.toString(): dec(value),
    },
    byModel: {
      for (final m in asRows(j['modellar']))
        asInt(m['model_id']) ?? 0: ModelProfit(asInt(m['model_id']) ?? 0)
          ..parts = asInt(m['dona']) ?? 0
          ..income = dec(m['tushum'])
          ..cost = dec(m['tannarx'])
          ..costKnown = m['tannarx_aniq'] != false,
    },
  );

  final Decimal income;

  /// Sotilgan mahsulot tannarxi (material + ish haqi).
  final Decimal costOfSales;
  final Decimal expenses;

  /// Brak qilingan mato qiymati.
  final Decimal fabricDefects;

  /// Qabulda chiqqan buzilgan donalar qiymati.
  final Decimal pieceDefects;
  final int defectPieces;
  final int soldParts;

  /// Narxsiz sotuvlar (tushumga ham, tannarxga ham kirmadi).
  final int unpricedSales;

  /// Tannarxi noma'lum sotilgan donalar (foyda taxminiy).
  final int uncostedSales;
  final Map<int, ModelProfit> byModel;
  final Map<String, Decimal> expensesByKind;

  /// Umumiy xarajat 1 qismga (o'tgan oy, ma'lumot uchun).
  final Decimal? overheadPerPart;

  /// Foyda = tushum − tannarx − xarajatlar − brak (serverdan).
  final Decimal profit;

  /// Foyda tushumning necha foizi; tushum 0 bo'lsa null.
  final int? marginPercent;

  Decimal get defects => fabricDefects + pieceDefects;
  Decimal get grossProfit => income - costOfSales;
}

/// Ombor qiymati (`GET /hisobotlar/ombor-qiymati`).
class StockValue {
  const StockValue({
    required this.fabricTotal,
    required this.fabrics,
    required this.goodsTotal,
    this.uncostedPieces = 0,
  });

  factory StockValue.fromJson(Map<String, dynamic> j) => StockValue(
    fabricTotal: dec(j['mato_qiymati']),
    goodsTotal: dec(j['tayyor_qiymati']),
    uncostedPieces: asInt(j['tannarxsiz_dona']) ?? 0,
    fabrics: [
      for (final m in asRows(j['matolar']))
        (
          fabricId: asInt(m['mato_id']) ?? 0,
          branchId: asInt(m['filial_id']),
          stock: dec(m['qoldiq']),
          value: _decOrNull(m['qiymat']),
        ),
    ],
  );

  final Decimal fabricTotal;
  final List<({int fabricId, int? branchId, Decimal stock, Decimal? value})>
  fabrics;
  final Decimal goodsTotal;
  final int uncostedPieces;
}

/// Jarayon (`GET /hisobotlar/jarayon`): bo'lim × model, komplekt hisobida.
class ProcessRow {
  const ProcessRow({
    required this.branchId,
    required this.departmentId,
    required this.modelId,
    required this.busy,
    required this.done,
    required this.defects,
  });

  factory ProcessRow.fromJson(Map<String, dynamic> j) => ProcessRow(
    branchId: asInt(j['filial_id']),
    departmentId: asInt(j['bolim_id']) ?? 0,
    modelId: asInt(j['model_id']) ?? 0,
    busy: asInt(j['ishda']) ?? 0,
    done: asInt(j['tayyor']) ?? 0,
    defects: asInt(j['brak']) ?? 0,
  );

  final int? branchId;
  final int departmentId;
  final int modelId;

  /// Hozir ishda (Jarayonda), sanasidan qat'i nazar.
  final int busy;

  /// Davrda qabul qilingan.
  final int done;
  final int defects;
}
