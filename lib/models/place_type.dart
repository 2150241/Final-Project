import 'package:json_annotation/json_annotation.dart';

part 'place_type.g.dart';

@JsonSerializable()
class PlaceType {
  final String id;
  @JsonKey(defaultValue: '')
  final String name;

  const PlaceType({required this.id, required this.name});

  factory PlaceType.fromJson(Map<String, dynamic> json) =>
      _$PlaceTypeFromJson(json);
  Map<String, dynamic> toJson() => _$PlaceTypeToJson(this);

  factory PlaceType.fromFirestore(Map<String, dynamic> data, String id) =>
      PlaceType.fromJson({...data, 'id': id});
}
