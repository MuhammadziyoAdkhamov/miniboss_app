import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/stage.dart';

part 'batch.freezed.dart';
part 'batch.g.dart';

/// `MaterialOut`: partiyaga berilgan lot.
@freezed
abstract class BatchMaterial with _$BatchMaterial {
  const factory BatchMaterial({
    required int rawMaterialId,
    required String name,
    String? color,
    required String kg,
  }) = _BatchMaterial;

  factory BatchMaterial.fromJson(Map<String, dynamic> json) =>
      _$BatchMaterialFromJson(json);
}

/// `BatchOut`: ro'yxatdagi partiya.
@freezed
abstract class Batch with _$Batch {
  const factory Batch({
    required int id,
    required String code,
    required int filialId,
    int? modelId,
    String? modelName,
    int? cutQty,
    required String status,
    String? note,
    String? photoUrl,
    String? thumbUrl,
    @Default('0.000') String totalKg,
    @Default([]) List<BatchMaterial> materials,
    required String createdAt,
    @Default([]) List<StageState> stages,
  }) = _Batch;

  factory Batch.fromJson(Map<String, dynamic> json) => _$BatchFromJson(json);
}

/// `StageState`: bosqich holati (bajarilgan, brak, kutayotgan).
/// O'chirilgan bosqich uchun `waiting` = null.
@freezed
abstract class StageState with _$StageState {
  const StageState._();

  const factory StageState({
    required String stage,
    required String name,
    required int done,
    required int brak,
    int? waiting,
  }) = _StageState;

  factory StageState.fromJson(Map<String, dynamic> json) =>
      _$StageStateFromJson(json);

  Stage get kind => Stage.parse(stage);
}

/// `WorkOut`: "Bajarildi" yozuvi.
@freezed
abstract class StageWork with _$StageWork {
  const StageWork._();

  const factory StageWork({
    required int id,
    required int batchId,
    required String stage,
    required int workerId,
    String? workerName,
    required int qty,
    required int rateUzs,
    required int amountUzs,
    required String date,
  }) = _StageWork;

  factory StageWork.fromJson(Map<String, dynamic> json) =>
      _$StageWorkFromJson(json);

  Stage get kind => Stage.parse(stage);
}

/// `DefectOut`: brak yozuvi.
@freezed
abstract class Defect with _$Defect {
  const Defect._();

  const factory Defect({
    required int id,
    required int batchId,
    required String stage,
    required int qty,
    String? note,
    required String date,
  }) = _Defect;

  factory Defect.fromJson(Map<String, dynamic> json) => _$DefectFromJson(json);

  Stage get kind => Stage.parse(stage);
}

/// `StageCostOut`.
@freezed
abstract class StageCost with _$StageCost {
  const factory StageCost({
    required String stage,
    required String name,
    required int qty,
    required int amountUzs,
    required int unitUzs,
  }) = _StageCost;

  factory StageCost.fromJson(Map<String, dynamic> json) =>
      _$StageCostFromJson(json);
}

/// `CostOut`: partiya tannarxi (faqat Boshliq).
@freezed
abstract class BatchCost with _$BatchCost {
  const factory BatchCost({
    required int materialUzs,
    required int cutQty,
    required int materialUnitUzs,
    @Default([]) List<StageCost> stages,
    required int wagesUnitUzs,
    required int productionUnitUzs,
    required int overheadUnitUzs,
    required int unitCostUzs,
    required int producedQty,
    required int soldQty,
    required int availableQty,
  }) = _BatchCost;

  factory BatchCost.fromJson(Map<String, dynamic> json) =>
      _$BatchCostFromJson(json);
}

/// `BatchDetail`: partiya sahifasi.
@freezed
abstract class BatchDetail with _$BatchDetail {
  const BatchDetail._();

  const factory BatchDetail({
    required int id,
    required String code,
    required int filialId,
    int? modelId,
    String? modelName,
    int? cutQty,
    required String status,
    String? note,
    String? photoUrl,
    String? thumbUrl,
    @Default('0.000') String totalKg,
    @Default([]) List<BatchMaterial> materials,
    required String createdAt,
    @Default([]) List<StageState> stages,
    @Default([]) List<StageWork> works,
    @Default([]) List<Defect> defects,
    BatchCost? cost,
  }) = _BatchDetail;

  factory BatchDetail.fromJson(Map<String, dynamic> json) =>
      _$BatchDetailFromJson(json);

  StageState? stateOf(Stage s) {
    for (final st in stages) {
      if (st.stage == s.api) return st;
    }
    return null;
  }

  bool get isDone => status == 'done';
}
