import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'firestore_converters.dart';

part 'place.g.dart';

@JsonSerializable()
class Place {
  final String id;
  @DocumentReferenceListConverter()
  final List<DocumentReference> cuisineID;
  @GeoPointConverter()
  final GeoPoint? location;
  @JsonKey(defaultValue: '')
  final String name;
  @DocumentReferenceConverter()
  final DocumentReference? placeType;
  @NumToDoubleConverter()
  final double ratingAverage;
  @JsonKey(defaultValue: 0)
  final int ratingCount;

  const Place({
    required this.id,
    required this.cuisineID,
    this.location,
    required this.name,
    this.placeType,
    required this.ratingAverage,
    required this.ratingCount,
  });

  factory Place.fromJson(Map<String, dynamic> json) => _$PlaceFromJson(json);
  Map<String, dynamic> toJson() => _$PlaceToJson(this);

  factory Place.fromFirestore(Map<String, dynamic> data, String id) =>
      Place.fromJson({...data, 'id': id});
}
