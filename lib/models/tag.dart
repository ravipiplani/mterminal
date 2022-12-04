import 'package:json_annotation/json_annotation.dart';

import '../config/keys.dart';

part 'tag.g.dart';

@JsonSerializable()
class Tag {
  Tag({required this.id, required this.name, this.deletedOn});

  factory Tag.fromJson(Map<String, dynamic> json) => _$TagFromJson(json);

  final int id;
  final String name;
  @JsonKey(name: Keys.deletedOn)
  final DateTime? deletedOn;

  Map<String, dynamic> toJson() => _$TagToJson(this);

  @override
  String toString() {
    return 'Tag{id: $id, name: $name, deletedOn: $deletedOn}';
  }
}
