import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';

part 'app_device.g.dart';

@JsonSerializable()
class AppDevice {
  AppDevice({required this.id, required this.name, required this.lastActiveAt});

  factory AppDevice.fromJson(Map<String, dynamic> json) => _$AppDeviceFromJson(json);

  final int id;
  final String name;
  @JsonKey(name: Keys.lastActiveAt)
  final DateTime lastActiveAt;

  Map<String, dynamic> toJson() => _$AppDeviceToJson(this);

  @override
  String toString() {
    return 'AppDevice{id: $id, name: $name, lastActiveAt: $lastActiveAt}';
  }
}
