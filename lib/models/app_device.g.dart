// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_device.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppDevice _$AppDeviceFromJson(Map<String, dynamic> json) => AppDevice(
      id: json['id'] as int,
      name: json['name'] as String,
      lastActiveAt: json['lastActiveAt'] == null
          ? null
          : DateTime.parse(json['lastActiveAt'] as String),
    );

Map<String, dynamic> _$AppDeviceToJson(AppDevice instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'lastActiveAt': instance.lastActiveAt?.toIso8601String(),
    };
