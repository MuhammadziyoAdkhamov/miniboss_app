import 'package:freezed_annotation/freezed_annotation.dart';

import 'role.dart';

part 'user.freezed.dart';
part 'user.g.dart';

/// `UserOut`: foydalanuvchi, roli va filiali.
@freezed
abstract class User with _$User {
  const factory User({
    required int id,
    required String fullName,
    String? phone,
    required Role role,
    int? filialId,
    String? filialName,
    required bool isActive,
  }) = _User;

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

/// `TokensOut`: login, refresh va parol o'zgartirish javobi.
@freezed
abstract class Tokens with _$Tokens {
  const factory Tokens({
    required String access,
    required String refresh,
    required int expiresIn,
    required User user,
  }) = _Tokens;

  factory Tokens.fromJson(Map<String, dynamic> json) => _$TokensFromJson(json);
}

/// `FilialOut`.
@freezed
abstract class Filial with _$Filial {
  const factory Filial({
    required int id,
    required String name,
    required bool isMain,
  }) = _Filial;

  factory Filial.fromJson(Map<String, dynamic> json) => _$FilialFromJson(json);
}
