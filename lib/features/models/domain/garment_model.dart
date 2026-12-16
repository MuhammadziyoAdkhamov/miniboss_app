import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/stage.dart';

part 'garment_model.freezed.dart';
part 'garment_model.g.dart';

/// `ModelOut`: tikiladigan model (8 bosqich narxlari bilan).
@freezed
abstract class GarmentModel with _$GarmentModel {
  const GarmentModel._();

  const factory GarmentModel({
    required int id,
    required String name,
    String? color,
    String? photoUrl,
    String? thumbUrl,
    int? dtfPriceUzs,
    required bool isActive,
    @Default([]) List<ModelPart> parts,
    @Default([]) List<ModelStage> stages,
  }) = _GarmentModel;

  factory GarmentModel.fromJson(Map<String, dynamic> json) =>
      _$GarmentModelFromJson(json);

  ModelStage? stageOf(Stage s) {
    for (final st in stages) {
      if (st.stage == s.api) return st;
    }
    return null;
  }

  /// Bir dona uchun jami ish haqi (yoqilgan bosqichlar stavkasi).
  int get unitWage =>
      stages.where((s) => s.enabled).fold(0, (a, s) => a + s.rateUzs);
}

@freezed
abstract class ModelPart with _$ModelPart {
  const factory ModelPart({
    int? id,
    required String name,
    @Default(0) int sort,
  }) = _ModelPart;

  factory ModelPart.fromJson(Map<String, dynamic> json) =>
      _$ModelPartFromJson(json);
}

@freezed
abstract class ModelStage with _$ModelStage {
  const factory ModelStage({
    required String stage,
    required bool enabled,
    @Default(0) int priceUzs,
    @Default(0) int extraUzs,
    @Default(0) int rateUzs,
  }) = _ModelStage;

  factory ModelStage.fromJson(Map<String, dynamic> json) =>
      _$ModelStageFromJson(json);
}
