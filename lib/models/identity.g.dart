// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'identity.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Identity _$IdentityFromJson(Map<String, dynamic> json) => Identity(
      id: json['id'] as int,
      name: json['name'] as String,
      type: $enumDecode(_$IdentityTypeEnumMap, json['type']),
      password: json['password'] as String,
      pemKey: json['pem_key'] as String,
    );

Map<String, dynamic> _$IdentityToJson(Identity instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$IdentityTypeEnumMap[instance.type]!,
      'password': instance.password,
      'pem_key': instance.pemKey,
    };

const _$IdentityTypeEnumMap = {
  IdentityType.password: 1,
  IdentityType.pemKey: 2,
};
