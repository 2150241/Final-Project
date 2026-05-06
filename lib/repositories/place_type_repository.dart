import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/place_type.dart';

class PlaceTypeRepository {
  final FirebaseFirestore _db;

  // Optional injection allows a mock db to be passed in tests.
  PlaceTypeRepository({FirebaseFirestore? db})
    : _db = db ?? FirebaseFirestore.instance;

  Stream<List<PlaceType>> watchAll() {
    return _db
        .collection('placeTypes')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PlaceType.fromFirestore(doc.data(), doc.id))
              .toList(),
        );
  }
}
