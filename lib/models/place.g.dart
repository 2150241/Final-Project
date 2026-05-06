// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Place _$PlaceFromJson(Map<String, dynamic> json) => Place(
  id: json['id'] as String,
  cuisineID: const DocumentReferenceListConverter().fromJson(json['cuisineID']),
  location: const GeoPointConverter().fromJson(json['location']),
  name: json['name'] as String? ?? '',
  placeType: const DocumentReferenceConverter().fromJson(json['placeType']),
  ratingAverage: const NumToDoubleConverter().fromJson(json['ratingAverage']),
  ratingCount: (json['ratingCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PlaceToJson(Place instance) => <String, dynamic>{
  'id': instance.id,
  'cuisineID': const DocumentReferenceListConverter().toJson(
    instance.cuisineID,
  ),
  'location': const GeoPointConverter().toJson(instance.location),
  'name': instance.name,
  'placeType': const DocumentReferenceConverter().toJson(instance.placeType),
  'ratingAverage': const NumToDoubleConverter().toJson(instance.ratingAverage),
  'ratingCount': instance.ratingCount,
};
