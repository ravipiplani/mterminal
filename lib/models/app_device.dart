import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';

part 'app_device.g.dart';

@JsonSerializable()
class AppDevice {
  AppDevice({required this.model, required this.identifier, required this.id, required this.name, required this.lastActiveAt});

  factory AppDevice.fromJson(Map<String, dynamic> json) => _$AppDeviceFromJson(json);

  final int id;
  final String name;
  final String model;
  final String identifier;
  @JsonKey(name: Keys.lastActiveAt)
  final DateTime lastActiveAt;

  Map<String, dynamic> toJson() => _$AppDeviceToJson(this);

  @override
  String toString() {
    return 'AppDevice{id: $id, name: $name, model: $model, identifier: $identifier, lastActiveAt: $lastActiveAt}';
  }
}
