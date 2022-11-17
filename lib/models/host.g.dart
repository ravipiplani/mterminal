// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'host.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Host _$HostFromJson(Map<String, dynamic> json) => Host(
      address: json['address'] as String,
      port: json['port'] as int,
      username: json['username'] as String,
      identity: Identity.fromJson(json['identity'] as Map<String, dynamic>),
      id: json['id'] as int,
      name: json['name'] as String,
      tags: (json['tags'] as List<dynamic>)
          .map((e) => Tag.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$HostToJson(Host instance) => <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'address': instance.address,
      'port': instance.port,
      'username': instance.username,
      'identity': instance.identity,
      'tags': instance.tags,
    };
