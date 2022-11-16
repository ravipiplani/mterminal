import 'package:json_annotation/json_annotation.dart';
import 'package:terminal/config/keys.dart';

part 'identity.g.dart';

enum IdentityType {
  @JsonValue(1)
  password,
  @JsonValue(2)
  pemKey
}

@JsonSerializable()
class Identity {
  Identity({required this.id, required this.name, required this.type, required this.password, required this.pemKey});

  factory Identity.fromJson(Map<String, dynamic> json) => _$IdentityFromJson(json);

  final int id;
  final String name;
  final IdentityType type;
  final String password;
  @JsonKey(name: Keys.pemKey)
  final String pemKey;

  Map<String, dynamic> toJson() => _$IdentityToJson(this);

  @override
  String toString() {
    return 'Identity{id: $id, name: $name, type: $type}';
  }
}