import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'firestore_converters.dart';

part 'deal.g.dart';

@JsonSerializable()
class Deal {
  final String id;
  @JsonKey(defaultValue: '')
  final String dealName;
  @JsonKey(defaultValue: '')
  final String dealDesc;
  @DocumentReferenceConverter()
  final DocumentReference? placeID;
  @DocumentReferenceListConverter()
  final List<DocumentReference> cuisineID;
  @DocumentReferenceListConverter()
  final List<DocumentReference> mealType;
  @TimestampConverter()
  final Timestamp? createdAt;
  @TimestampConverter()
  final Timestamp? expiresAt;

  const Deal({
    required this.id,
    required this.dealName,
    required this.dealDesc,
    this.placeID,
    required this.cuisineID,
    required this.mealType,
    this.createdAt,
    this.expiresAt,
  });

  factory Deal.fromJson(Map<String, dynamic> json) => _$DealFromJson(json);
  Map<String, dynamic> toJson() => _$DealToJson(this);

  factory Deal.fromFirestore(Map<String, dynamic> data, String id) =>
      Deal.fromJson({...data, 'id': id});
}
