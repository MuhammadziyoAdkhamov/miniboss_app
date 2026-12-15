import 'package:freezed_annotation/freezed_annotation.dart';

part 'activity.freezed.dart';
part 'activity.g.dart';

/// `ActivityOut`: faoliyat lentasi yozuvi.
@freezed
abstract class ActivityEntry with _$ActivityEntry {
  const factory ActivityEntry({
    required int id,
    int? userId,
    String? userName,
    String? role,
    int? filialId,
    required String action,
    required String entity,
    int? entityId,
    required String text,
    Map<String, dynamic>? before,
    Map<String, dynamic>? after,
    required String at,
  }) = _ActivityEntry;

  factory ActivityEntry.fromJson(Map<String, dynamic> json) =>
      _$ActivityEntryFromJson(json);
}
