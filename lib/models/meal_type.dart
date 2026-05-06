import 'package:json_annotation/json_annotation.dart';

part 'meal_type.g.dart';

@JsonSerializable()
class MealType {
  final String id;
  @JsonKey(defaultValue: '')
  final String name;

  const MealType({required this.id, required this.name});

  factory MealType.fromJson(Map<String, dynamic> json) =>
      _$MealTypeFromJson(json);
  Map<String, dynamic> toJson() => _$MealTypeToJson(this);

  factory MealType.fromFirestore(Map<String, dynamic> data, String id) =>
      MealType.fromJson({...data, 'id': id});
}
