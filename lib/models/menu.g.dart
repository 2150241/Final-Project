// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Menu _$MenuFromJson(Map<String, dynamic> json) => Menu(
  id: json['id'] as String,
  placeID: const DocumentReferenceConverter().fromJson(json['placeID']),
  name: json['name'] as String? ?? '',
);

Map<String, dynamic> _$MenuToJson(Menu instance) => <String, dynamic>{
  'id': instance.id,
  'placeID': const DocumentReferenceConverter().toJson(instance.placeID),
  'name': instance.name,
};
