// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'batch.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_BatchMaterial _$BatchMaterialFromJson(Map<String, dynamic> json) =>
    _BatchMaterial(
      rawMaterialId: (json['raw_material_id'] as num).toInt(),
      name: json['name'] as String,
      color: json['color'] as String?,
      kg: json['kg'] as String,
    );

Map<String, dynamic> _$BatchMaterialToJson(_BatchMaterial instance) =>
    <String, dynamic>{
      'raw_material_id': instance.rawMaterialId,
      'name': instance.name,
      'color': instance.color,
      'kg': instance.kg,
    };

_Batch _$BatchFromJson(Map<String, dynamic> json) => _Batch(
  id: (json['id'] as num).toInt(),
  code: json['code'] as String,
  filialId: (json['filial_id'] as num).toInt(),
  modelId: (json['model_id'] as num?)?.toInt(),
  modelName: json['model_name'] as String?,
  cutQty: (json['cut_qty'] as num?)?.toInt(),
  status: json['status'] as String,
  note: json['note'] as String?,
  photoUrl: json['photo_url'] as String?,
  thumbUrl: json['thumb_url'] as String?,
  totalKg: json['total_kg'] as String? ?? '0.000',
  materials:
      (json['materials'] as List<dynamic>?)
          ?.map((e) => BatchMaterial.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  createdAt: json['created_at'] as String,
  stages:
      (json['stages'] as List<dynamic>?)
          ?.map((e) => StageState.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$BatchToJson(_Batch instance) => <String, dynamic>{
  'id': instance.id,
  'code': instance.code,
  'filial_id': instance.filialId,
  'model_id': instance.modelId,
  'model_name': instance.modelName,
  'cut_qty': instance.cutQty,
  'status': instance.status,
  'note': instance.note,
  'photo_url': instance.photoUrl,
  'thumb_url': instance.thumbUrl,
  'total_kg': instance.totalKg,
  'materials': instance.materials.map((e) => e.toJson()).toList(),
  'created_at': instance.createdAt,
  'stages': instance.stages.map((e) => e.toJson()).toList(),
};

_StageState _$StageStateFromJson(Map<String, dynamic> json) => _StageState(
  stage: json['stage'] as String,
  name: json['name'] as String,
  done: (json['done'] as num).toInt(),
  brak: (json['brak'] as num).toInt(),
  waiting: (json['waiting'] as num?)?.toInt(),
);

Map<String, dynamic> _$StageStateToJson(_StageState instance) =>
    <String, dynamic>{
      'stage': instance.stage,
      'name': instance.name,
      'done': instance.done,
      'brak': instance.brak,
      'waiting': instance.waiting,
    };

_StageWork _$StageWorkFromJson(Map<String, dynamic> json) => _StageWork(
  id: (json['id'] as num).toInt(),
  batchId: (json['batch_id'] as num).toInt(),
  stage: json['stage'] as String,
  workerId: (json['worker_id'] as num).toInt(),
  workerName: json['worker_name'] as String?,
  qty: (json['qty'] as num).toInt(),
  rateUzs: (json['rate_uzs'] as num).toInt(),
  amountUzs: (json['amount_uzs'] as num).toInt(),
  date: json['date'] as String,
);

Map<String, dynamic> _$StageWorkToJson(_StageWork instance) =>
    <String, dynamic>{
      'id': instance.id,
      'batch_id': instance.batchId,
      'stage': instance.stage,
      'worker_id': instance.workerId,
      'worker_name': instance.workerName,
      'qty': instance.qty,
      'rate_uzs': instance.rateUzs,
      'amount_uzs': instance.amountUzs,
      'date': instance.date,
    };

_Defect _$DefectFromJson(Map<String, dynamic> json) => _Defect(
  id: (json['id'] as num).toInt(),
  batchId: (json['batch_id'] as num).toInt(),
  stage: json['stage'] as String,
  qty: (json['qty'] as num).toInt(),
  note: json['note'] as String?,
  date: json['date'] as String,
);

Map<String, dynamic> _$DefectToJson(_Defect instance) => <String, dynamic>{
  'id': instance.id,
  'batch_id': instance.batchId,
  'stage': instance.stage,
  'qty': instance.qty,
  'note': instance.note,
  'date': instance.date,
};

_StageCost _$StageCostFromJson(Map<String, dynamic> json) => _StageCost(
  stage: json['stage'] as String,
  name: json['name'] as String,
  qty: (json['qty'] as num).toInt(),
  amountUzs: (json['amount_uzs'] as num).toInt(),
  unitUzs: (json['unit_uzs'] as num).toInt(),
);

Map<String, dynamic> _$StageCostToJson(_StageCost instance) =>
    <String, dynamic>{
      'stage': instance.stage,
      'name': instance.name,
      'qty': instance.qty,
      'amount_uzs': instance.amountUzs,
      'unit_uzs': instance.unitUzs,
    };

_BatchCost _$BatchCostFromJson(Map<String, dynamic> json) => _BatchCost(
  materialUzs: (json['material_uzs'] as num).toInt(),
  cutQty: (json['cut_qty'] as num).toInt(),
  materialUnitUzs: (json['material_unit_uzs'] as num).toInt(),
  stages:
      (json['stages'] as List<dynamic>?)
          ?.map((e) => StageCost.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  wagesUnitUzs: (json['wages_unit_uzs'] as num).toInt(),
  productionUnitUzs: (json['production_unit_uzs'] as num).toInt(),
  overheadUnitUzs: (json['overhead_unit_uzs'] as num).toInt(),
  unitCostUzs: (json['unit_cost_uzs'] as num).toInt(),
  producedQty: (json['produced_qty'] as num).toInt(),
  soldQty: (json['sold_qty'] as num).toInt(),
  availableQty: (json['available_qty'] as num).toInt(),
);

Map<String, dynamic> _$BatchCostToJson(_BatchCost instance) =>
    <String, dynamic>{
      'material_uzs': instance.materialUzs,
      'cut_qty': instance.cutQty,
      'material_unit_uzs': instance.materialUnitUzs,
      'stages': instance.stages.map((e) => e.toJson()).toList(),
      'wages_unit_uzs': instance.wagesUnitUzs,
      'production_unit_uzs': instance.productionUnitUzs,
      'overhead_unit_uzs': instance.overheadUnitUzs,
      'unit_cost_uzs': instance.unitCostUzs,
      'produced_qty': instance.producedQty,
      'sold_qty': instance.soldQty,
      'available_qty': instance.availableQty,
    };

_BatchDetail _$BatchDetailFromJson(Map<String, dynamic> json) => _BatchDetail(
  id: (json['id'] as num).toInt(),
  code: json['code'] as String,
  filialId: (json['filial_id'] as num).toInt(),
  modelId: (json['model_id'] as num?)?.toInt(),
  modelName: json['model_name'] as String?,
  cutQty: (json['cut_qty'] as num?)?.toInt(),
  status: json['status'] as String,
  note: json['note'] as String?,
  photoUrl: json['photo_url'] as String?,
  thumbUrl: json['thumb_url'] as String?,
  totalKg: json['total_kg'] as String? ?? '0.000',
  materials:
      (json['materials'] as List<dynamic>?)
          ?.map((e) => BatchMaterial.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  createdAt: json['created_at'] as String,
  stages:
      (json['stages'] as List<dynamic>?)
          ?.map((e) => StageState.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  works:
      (json['works'] as List<dynamic>?)
          ?.map((e) => StageWork.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  defects:
      (json['defects'] as List<dynamic>?)
          ?.map((e) => Defect.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  cost: json['cost'] == null
      ? null
      : BatchCost.fromJson(json['cost'] as Map<String, dynamic>),
);

Map<String, dynamic> _$BatchDetailToJson(_BatchDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'code': instance.code,
      'filial_id': instance.filialId,
      'model_id': instance.modelId,
      'model_name': instance.modelName,
      'cut_qty': instance.cutQty,
      'status': instance.status,
      'note': instance.note,
      'photo_url': instance.photoUrl,
      'thumb_url': instance.thumbUrl,
      'total_kg': instance.totalKg,
      'materials': instance.materials.map((e) => e.toJson()).toList(),
      'created_at': instance.createdAt,
      'stages': instance.stages.map((e) => e.toJson()).toList(),
      'works': instance.works.map((e) => e.toJson()).toList(),
      'defects': instance.defects.map((e) => e.toJson()).toList(),
      'cost': instance.cost?.toJson(),
    };
