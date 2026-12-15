import 'package:json_annotation/json_annotation.dart';

/// Server rollari (`UserOut.role`).
@JsonEnum(fieldRename: FieldRename.snake)
enum Role {
  boss,
  headManager,
  assistantManager,
  storekeeper,
  seller;

  /// API qiymati: `head_manager` va h.k.
  String get apiValue => switch (this) {
    Role.boss => 'boss',
    Role.headManager => 'head_manager',
    Role.assistantManager => 'assistant_manager',
    Role.storekeeper => 'storekeeper',
    Role.seller => 'seller',
  };

  /// Filial qoidasi (TZ 6.11).
  FilialRule get filialRule => switch (this) {
    Role.headManager || Role.storekeeper => FilialRule.mainAuto,
    Role.assistantManager => FilialRule.secondaryRequired,
    Role.boss || Role.seller => FilialRule.none,
  };
}

/// Rolga qarab filial maydoni qanday to'ldiriladi.
enum FilialRule {
  /// Avtomatik 1-filial (asosiy).
  mainAuto,

  /// Majburiy: 2- yoki 3-filial.
  secondaryRequired,

  /// Filial yo'q.
  none,
}
