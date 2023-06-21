// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_device.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppDevice _$AppDeviceFromJson(Map<String, dynamic> json) => AppDevice(
      id: json['id'] as int,
      name: json['name'] as String,
      lastActiveAt: DateTime.parse(json['last_active_at'] as String),
    );

Map<String, dynamic> _$AppDeviceToJson(AppDevice instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'last_active_at': instance.lastActiveAt.toIso8601String(),
    };
