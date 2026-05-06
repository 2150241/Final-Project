import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

class TimestampConverter implements JsonConverter<Timestamp?, Object?> {
  const TimestampConverter();
  @override
  Timestamp? fromJson(Object? json) => json as Timestamp?;
  @override
  Object? toJson(Timestamp? ts) => ts;
}

class DocumentReferenceConverter
    implements JsonConverter<DocumentReference?, Object?> {
  const DocumentReferenceConverter();
  @override
  DocumentReference? fromJson(Object? json) => json as DocumentReference?;
  @override
  Object? toJson(DocumentReference? ref) => ref;
}

class GeoPointConverter implements JsonConverter<GeoPoint?, Object?> {
  const GeoPointConverter();
  @override
  GeoPoint? fromJson(Object? json) => json as GeoPoint?;
  @override
  Object? toJson(GeoPoint? point) => point;
}

class DocumentReferenceListConverter
    implements JsonConverter<List<DocumentReference>, Object?> {
  const DocumentReferenceListConverter();
  @override
  List<DocumentReference> fromJson(Object? json) {
    if (json == null) return [];
    if (json is List) return json.whereType<DocumentReference>().toList();
    if (json is DocumentReference) return [json];
    return [];
  }
  @override
  Object? toJson(List<DocumentReference> refs) => refs;
}

class NumToDoubleConverter implements JsonConverter<double, Object?> {
  const NumToDoubleConverter();
  @override
  double fromJson(Object? json) => (json as num?)?.toDouble() ?? 0.0;
  @override
  Object? toJson(double value) => value;
}
