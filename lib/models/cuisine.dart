import 'package:json_annotation/json_annotation.dart';

part 'cuisine.g.dart';

@JsonSerializable()
class Cuisine {
  final String id;
  @JsonKey(defaultValue: '')
  final String name;

  const Cuisine({required this.id, required this.name});

  factory Cuisine.fromJson(Map<String, dynamic> json) =>
      _$CuisineFromJson(json);
  Map<String, dynamic> toJson() => _$CuisineToJson(this);

  factory Cuisine.fromFirestore(Map<String, dynamic> data, String id) =>
      Cuisine.fromJson({...data, 'id': id});
}
