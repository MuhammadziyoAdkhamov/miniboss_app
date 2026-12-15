import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/domain/stage.dart';

part 'worker.freezed.dart';
part 'worker.g.dart';

/// `WorkerOut`: hodim (ilovaga kirmaydi).
@freezed
abstract class Worker with _$Worker {
  const Worker._();

  const factory Worker({
    required int id,
    required int filialId,
    required String fullName,
    String? phone,
    required String position,
    required bool isActive,
    String? hiredAt,
    String? firedAt,
  }) = _Worker;

  factory Worker.fromJson(Map<String, dynamic> json) => _$WorkerFromJson(json);

  Stage get stage => Stage.parse(position);
}
