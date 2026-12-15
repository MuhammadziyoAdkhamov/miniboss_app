// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_User _$UserFromJson(Map<String, dynamic> json) => _User(
  id: (json['id'] as num).toInt(),
  fullName: json['full_name'] as String,
  phone: json['phone'] as String?,
  role: $enumDecode(_$RoleEnumMap, json['role']),
  filialId: (json['filial_id'] as num?)?.toInt(),
  filialName: json['filial_name'] as String?,
  isActive: json['is_active'] as bool,
);

Map<String, dynamic> _$UserToJson(_User instance) => <String, dynamic>{
  'id': instance.id,
  'full_name': instance.fullName,
  'phone': instance.phone,
  'role': _$RoleEnumMap[instance.role]!,
  'filial_id': instance.filialId,
  'filial_name': instance.filialName,
  'is_active': instance.isActive,
};

const _$RoleEnumMap = {
  Role.boss: 'boss',
  Role.headManager: 'head_manager',
  Role.assistantManager: 'assistant_manager',
  Role.storekeeper: 'storekeeper',
  Role.seller: 'seller',
};

_Tokens _$TokensFromJson(Map<String, dynamic> json) => _Tokens(
  access: json['access'] as String,
  refresh: json['refresh'] as String,
  expiresIn: (json['expires_in'] as num).toInt(),
  user: User.fromJson(json['user'] as Map<String, dynamic>),
);

Map<String, dynamic> _$TokensToJson(_Tokens instance) => <String, dynamic>{
  'access': instance.access,
  'refresh': instance.refresh,
  'expires_in': instance.expiresIn,
  'user': instance.user.toJson(),
};

_Filial _$FilialFromJson(Map<String, dynamic> json) => _Filial(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  isMain: json['is_main'] as bool,
);

Map<String, dynamic> _$FilialToJson(_Filial instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'is_main': instance.isMain,
};
