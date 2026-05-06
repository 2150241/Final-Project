import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'firestore_converters.dart';

part 'menu.g.dart';

@JsonSerializable()
class Menu {
  final String id;
  @DocumentReferenceConverter()
  final DocumentReference? placeID;
  @JsonKey(defaultValue: '')
  final String name;

  const Menu({required this.id, this.placeID, required this.name});

  factory Menu.fromJson(Map<String, dynamic> json) => _$MenuFromJson(json);
  Map<String, dynamic> toJson() => _$MenuToJson(this);

  factory Menu.fromFirestore(Map<String, dynamic> data, String id) =>
      Menu.fromJson({...data, 'id': id});
}
