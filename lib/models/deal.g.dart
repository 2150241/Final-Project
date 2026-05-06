// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'deal.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Deal _$DealFromJson(Map<String, dynamic> json) => Deal(
  id: json['id'] as String,
  dealName: json['dealName'] as String? ?? '',
  dealDesc: json['dealDesc'] as String? ?? '',
  placeID: const DocumentReferenceConverter().fromJson(json['placeID']),
  cuisineID: const DocumentReferenceListConverter().fromJson(json['cuisineID']),
  mealType: const DocumentReferenceListConverter().fromJson(json['mealType']),
  createdAt: const TimestampConverter().fromJson(json['createdAt']),
  expiresAt: const TimestampConverter().fromJson(json['expiresAt']),
);

Map<String, dynamic> _$DealToJson(Deal instance) => <String, dynamic>{
  'id': instance.id,
  'dealName': instance.dealName,
  'dealDesc': instance.dealDesc,
  'placeID': const DocumentReferenceConverter().toJson(instance.placeID),
  'cuisineID': const DocumentReferenceListConverter().toJson(
    instance.cuisineID,
  ),
  'mealType': const DocumentReferenceListConverter().toJson(instance.mealType),
  'createdAt': const TimestampConverter().toJson(instance.createdAt),
  'expiresAt': const TimestampConverter().toJson(instance.expiresAt),
};
